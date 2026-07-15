//
//  PairView.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import SwiftUI

struct PairView: View {
    var pair: Pair
    var onPairSelect: ((Pair) -> Void)?
    
    var body: some View {
        HStack {
            AsyncImage(url: pair.imageURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image.resizable().scaledToFit()
                case .failure:
                    Image(systemName: "questionmark.circle")
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 34, height: 34)
            .clipShape(.circle)
            Menu {
                Picker("Market", selection: Binding(
                    get: { pair },
                    set: { onPairSelect?($0) }
                )) {
                    ForEach(Pair.allCases, id: \.self) { pair in
                        Text(pair.displayName)
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(pair.displayName)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .contentShape(Rectangle())
                
            }
            .menuStyle(.borderlessButton)
            
            Spacer()
        }
        
        .padding(.horizontal, 12)
        .frame(height: 60)
        .background {
            RoundedRectangle(cornerRadius: 14).fill(Color(white: 0.13))
        }
    }
}

#Preview {
    PairView(pair: .btc_usd)
    PairView(pair: .eth_usd)
}
