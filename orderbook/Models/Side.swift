//
//  Side.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import SwiftUI

enum Side {
    case bid, ask

    var barColor: Color {
        switch self {
        case .bid: Color(red: 0.13, green: 0.35, blue: 0.29)
        case .ask: Color(red: 0.42, green: 0.16, blue: 0.16)
        }
    }

    var priceColor: Color {
        switch self {
        case .bid: Color(red: 0.35, green: 0.80, blue: 0.62)
        case .ask: Color(red: 0.92, green: 0.45, blue: 0.42)
        }
    }
}
