//
//  BookRowView.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/13/26.
//

import SwiftUI

struct BookRowView: View {
    let row: BookRowModel
    let side: Side
    
    @State private var flash: Double = 0

    var body: some View {
        HStack(spacing: 0) {
            Text(format(row.px, places: 0))
                .foregroundStyle(side.priceColor)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(format(row.sz, places: 5))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(format(row.total, places: 5))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.system(size: 12))
        .monospacedDigit()
        .padding(.horizontal, 14)
        .padding(.vertical, 3)
        .background(alignment: .leading) {
            GeometryReader { geo in
                Rectangle()
                    .fill(side.barColor)
                    .frame(width: geo.size.width * row.depthFraction)
                    .animation(.easeOut(duration: 0.25), value: row.depthFraction)
            }
        }
        .padding(.vertical, 2)
    }
    
    private func format(_ d: Decimal, places: Int) -> String {
        (d as NSDecimalNumber).doubleValue.formatted(
            .number.precision(.fractionLength(places)).grouping(.automatic)
        )
    }
            
}

#Preview {
    BookRowView(row: .init(id: "2", px: 2.1, sz: 3, total: 2, depthFraction: 0.5), side: .ask)
    BookRowView(row: .init(id: "2", px: 2.1, sz: 3, total: 2, depthFraction: 0.5), side: .bid)
}
