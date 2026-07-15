//
//  OrderBookService.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/12/26.
//

import Foundation

@MainActor
protocol OrderBookService {
    func subscribe(
        to symbol: String,
        nSigFigs: Int?
    ) async throws -> AsyncThrowingStream<BookModel, Error>
    func disconnect()
    func reconnect() async throws -> AsyncThrowingStream<BookModel, Error>
}

struct OrderBookState {
    enum WSError: Error {
        case connectionError(Error)
        case transportError
        case encodingError
        case decodingError(Error)
        case disconnected
        case closed
        case messageError
    }
}

final class OrderBookServiceImpl: OrderBookService {
    
    private struct ChannelPeek: Decodable {
        let channel: String
    }

    private struct Envelope<T: Decodable>: Decodable {
        let channel: String
        let data: T
    }
    
    private var continuation: AsyncThrowingStream<BookModel, Error>.Continuation?
    private var receiveTask: Task<Void, Never>?
    private var task: URLSessionWebSocketTask?
    private var currentSubscriptionModel: BookSubscriptionModel?
    // for reconnection
    private var lastSymbol: String?
    private var lastNSigFigs: Int?
    
    init() { }
    
    func subscribe(
        to symbol: String,
        nSigFigs: Int?
    ) async throws -> AsyncThrowingStream<BookModel, Error> {
        lastSymbol = symbol
        lastNSigFigs = nSigFigs
        
        if task == nil {
            task = makeTask()
        }
        
        let model = BookSubscriptionModel(
            method: .subscribe,
            symbol: symbol,
            nSigFigs: nSigFigs
        )
        
        guard let encodedModel = try? JSONEncoder().encode(model) else {
            throw OrderBookState.WSError.encodingError
        }

        try await unsubscribe()
        try await task?.send(.string(String(decoding: encodedModel, as: UTF8.self)))
        currentSubscriptionModel = model
        
        return connect()
    }
    
    private func connect() -> AsyncThrowingStream<BookModel, Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream(
            of: BookModel.self
        )

        self.continuation = continuation
        
        receiveTask = Task { [weak self] in
            guard let self else { return }
            do {
                while !Task.isCancelled {
                    guard let task else { break }
                    let message = try await task.receive()
                    var decoder = JSONDecoder()
                    switch message {
                    case let .string(text):
                        print(text)
                        let raw = Data(text.utf8)
                        let peek = try decoder.decode(ChannelPeek.self, from: raw)
                        switch peek.channel {
                        case "l2Book":
                            let envelope = try decoder.decode(Envelope<BookModel>.self, from: raw)
                            continuation.yield(envelope.data)
                        case "subscriptionResponse", "pong":
                            continue          // expected, not book data
                        default:
                            continue          // unknown channel — skip, don't throw
                        }
                    default:
                        throw OrderBookState.WSError.messageError
                    }
                }
            } catch is CancellationError {
                continuation.finish()
            } catch let error as DecodingError {
                continuation.finish(throwing: OrderBookState.WSError.decodingError(error))
            } catch let error as OrderBookState.WSError {
                continuation.finish(throwing: error)
            } catch {
                continuation.finish(throwing: OrderBookState.WSError.connectionError(error))
            }
        }
        
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.receiveTask?.cancel()
                self?.task?.cancel(with: .goingAway, reason: nil)
            }
            
        }
        
        return stream
    }
    
    private func unsubscribe() async throws {
        guard var currentSubscriptionModel else { return }
        
        currentSubscriptionModel.method = .unsubscribe
        
        guard let encodedUnsubscriptionModel = try? JSONEncoder().encode(currentSubscriptionModel) else {
            throw OrderBookState.WSError.encodingError
        }
        
        try await task?.send(.string(String(decoding: encodedUnsubscriptionModel, as: UTF8.self)))
    }
    
    func disconnect() {
        receiveTask?.cancel()
        receiveTask = nil
        continuation?.finish()
        continuation = nil
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        currentSubscriptionModel = nil    // socket's gone; nothing to unsubscribe from
    }
    
    func reconnect() async throws -> AsyncThrowingStream<BookModel, Error> {
        guard let lastSymbol else {
            throw OrderBookState.WSError.disconnected
        }
        task = makeTask()
        return try await subscribe(to: lastSymbol, nSigFigs: lastNSigFigs)
    }
    
    private func makeTask() -> URLSessionWebSocketTask {
        let task = URLSession.shared.webSocketTask(with: Constant.wsUrl)
        task.resume()
        return task
    }
    
    enum Constant {
        static let wsUrl: URL = URL(string: "wss://api.hyperliquid.xyz/ws")!
    }
}
