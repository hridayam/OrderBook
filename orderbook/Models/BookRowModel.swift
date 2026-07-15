//
//  BookRowModel.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import Foundation

struct BookRowModel: Identifiable {
    let id: String              // index within its side
    let px: Decimal
    let sz: Decimal
    let total: Decimal       // cumulative
    let depthFraction: Double  // total / maxTotal on this side, 0...1
}
