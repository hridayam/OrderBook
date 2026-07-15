//
//  TradePageViewModel.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import Foundation
import Observation

@Observable
final class TradePageViewModel {
    enum State {
        case idle
        case loading
        case error(Error)
        case data(Data)
        
        struct Data {
            var bidModels: [BookRowModel]
            var askModels: [BookRowModel]
            var spread: Decimal
            var spreadPCT: Decimal
        }
    }
    
    
    
    enum VMError: Error {
        case missingBidOrAskData
        case unableToGetSpread
    }
    
    let service: OrderBookService
    
    private(set) var state: State = .idle
    private(set) var selectedPair: Pair = .btc_usd
    private(set) var precision: Pair.PrecisionOption = Pair.btc_usd.defaultPrecision
    
    private var isIntentionallyDisconnected = false
    
    init(service: OrderBookService) {
        self.service = service
    }
    
    func connectWebSocket() {
        state = .loading
        Task { [weak self] in
            guard let self else { return }
            do {
                let stream = try await service.subscribe(to: selectedPair.baseCcy, nSigFigs: precision.nSigFigs)
                await handleData(in: stream)
            } catch {
                state = .error(error)
            }
        }
    }
    
    func appIsInBackground() {
        isIntentionallyDisconnected = true
        service.disconnect()
    }
    
    func appDidBecomeActive() {
        isIntentionallyDisconnected = false
        Task { await reconnectIfNeeded() }
    }
    
    func updatePair(to newPair: Pair) {
        guard selectedPair != newPair else {
            return
        }
        selectedPair = newPair
        precision = newPair.defaultPrecision
        connectWebSocket()
    }
    
    func updatePrecision(to newPrecision: Pair.PrecisionOption) {
        precision = newPrecision
        connectWebSocket()
    }
    
    private func reconnectIfNeeded() async {
        do {
            let stream = try await service.reconnect()
            await handleData(in: stream)
        } catch {
            state = .error(error)
        }
    }
    
    private func generateBookRowModels(
        _ data: [(Int, LevelModel, Decimal)],
        maxTotal: Decimal,
        idPrefix: String
    ) -> [BookRowModel] {
        var rowModels: [BookRowModel] = []
        for tuple in data {
            let id = tuple.0
            let level = tuple.1
            let total = tuple.2
            
            guard
                let px = Decimal(string: level.px),
                let sz = Decimal(string: level.sz)
            else {
                continue
            }
                    
            rowModels.append(BookRowModel(
                id: "\(idPrefix)-\(id)",
                px: px,
                sz: sz,
                total: total,
                depthFraction: NSDecimalNumber(decimal: total/maxTotal).doubleValue
            ))
        }
        
        return rowModels
    }
    
    private func handleData(in stream: AsyncThrowingStream<BookModel, any Error>) async {
        do {
            for try await update in stream {
                guard update.levels.count == 2 else {
                    state = .error(VMError.missingBidOrAskData)
                    return
                }
                
                let bids = update.levels[0]
                let asks = update.levels[1]
                
                let (bidsTuple, bidsTotal) = generateRowTuple(levels: bids)
                let (asksTuple, asksTotal) = generateRowTuple(levels: asks)
                
                let askRows = Array(generateBookRowModels(asksTuple, maxTotal: asksTotal, idPrefix: "ask").reversed()) // red
                let bidRows = generateBookRowModels(bidsTuple, maxTotal: bidsTotal, idPrefix: "bid") // green
                
                guard
                    let bestBid = Decimal(string: bids.first?.px ?? ""),
                    let bestAsk = Decimal(string: asks.first?.px ?? "")
                else {
                    state = .error(VMError.unableToGetSpread)
                    return
                }
                
                let spread = bestAsk - bestBid
                let spreadPct = spread / bestAsk * 100
                
                state = .data(
                    .init(
                        bidModels: bidRows,
                        askModels: askRows,
                        spread: spread,
                        spreadPCT: spreadPct
                    )
                )
            }
        } catch {
            if isIntentionallyDisconnected { return }
            if error is CancellationError { return }
            state = .error(error)
        }
    }
    
    private func generateRowTuple(
        levels: [LevelModel]
    ) -> ([(idx: Int, LevelModel, running: Decimal)], total: Decimal) {
        var running: Decimal = 0
        
        let tuple = levels.enumerated().map { i, level in
            running += Decimal(string: level.sz) ?? 0
            return (idx: i, level, running: running)
        }
        
        return (tuple, total: running)
    }
}
