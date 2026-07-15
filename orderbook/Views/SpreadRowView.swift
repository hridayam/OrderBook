//
//  SpreadRowView.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import SwiftUI

struct SpreadRowView: View {
    let spread: Decimal
    let spreadPct: Decimal

    var body: some View {
        HStack(spacing: 0) {
            Text("Spread")
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(format(spread, places: 1))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("\(format(spreadPct, places: 3))%")
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.system(size: 12))
        .monospacedDigit()
        .padding(.horizontal, 14)
        .frame(height: 32)
        .background(Color(red: 0.16, green: 0.16, blue: 0.16))
    }

    private func format(_ d: Decimal, places: Int) -> String {
        (d as NSDecimalNumber).doubleValue.formatted(
            .number.precision(.fractionLength(places)).grouping(.automatic)
        )
    }
}

#Preview {
    SpreadRowView(spread: 1, spreadPct: 0.0015)
        .background(.black)
}
