//
//  TradePageView.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/12/26.
//

import SwiftUI

struct TradePageView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State var viewModel: TradePageViewModel = .init(
        service: OrderBookServiceImpl()
    )
    
    var body: some View {
        VStack {
            PairView(pair: viewModel.selectedPair) { pair in
                viewModel.updatePair(to: pair)
            }
            Spacer()
            switch viewModel.state {
            case .idle:
                Spacer()
            case .loading:
                Spacer()
                ProgressView()
                Spacer()
            case .error(let error):
                Spacer()
                Text(error.localizedDescription).foregroundStyle(.red)
                Spacer()
            case .data(let data):
                VStack(spacing: 0) {
                    ForEach(data.askModels.suffix(12)) { model in
                        BookRowView(row: model, side: .ask)
                    }
                    SpreadRowView(spread: data.spread, spreadPct: data.spreadPCT)
                    ForEach(data.bidModels.prefix(12)) { model in
                        BookRowView(row: model, side: .bid)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(red: 0.13, green: 0.13, blue: 0.13))
                )
                
            }
            Spacer()
            BookFooterView(
                pair: viewModel.selectedPair,
                selectedPrecisionOption: viewModel.precision
            ) { precision in
                viewModel.updatePrecision(to: precision)
            }
        }
        .padding()
        .background(Color(red: 0.10, green: 0.10, blue: 0.10))
        .onAppear {
            viewModel.connectWebSocket()
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                viewModel.appDidBecomeActive()
            case .background:
                viewModel.appIsInBackground()
            default:
                break
            }
        }
    }
}

#Preview {
    TradePageView()
}
