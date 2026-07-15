//
//  AvailablePairs.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import Foundation

enum Pair: CaseIterable {
    struct PrecisionOption: Identifiable, Hashable {
        let nSigFigs: Int?    // nil = full precision (omit key)
        let label: String     // display tick, e.g. "10", "0.1"

        var id: String { label }
    }

    case btc_usd
    case eth_usd
    
    var quoteCcy: String {
        return "USD"
    }
    
    var baseCcy: String {
        switch self {
        case .btc_usd:
            return "BTC"
        case .eth_usd:
            return "ETH"
        }
    }
    
    var displayName: String {
        return "\(baseCcy)-\(quoteCcy)"
    }
    
    var imageURL: URL? {
        URL(string: "https://raw.githubusercontent.com/spothq/cryptocurrency-icons/master/128/color/\(self.baseCcy.lowercased()).png")
    }
    
    var precisionOptions: [PrecisionOption] {
        switch self {
        case .btc_usd:
            return [
                .init(nSigFigs: nil, label: "1"),
                .init(nSigFigs: 4,   label: "10"),
                .init(nSigFigs: 3,   label: "100"),
                .init(nSigFigs: 2,   label: "1,000")
            ]
        case .eth_usd:
            return [
                .init(nSigFigs: nil,   label: "1"),
                .init(nSigFigs: 3,   label: "10"),
                .init(nSigFigs: 2,   label: "100")
            ]
        }
    }

    var defaultPrecision: PrecisionOption { precisionOptions[0] }
}
