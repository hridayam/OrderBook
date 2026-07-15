//
//  BookFooterView.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/14/26.
//

import SwiftUI

struct BookFooterView: View {
    let pair: Pair
    let selectedPrecisionOption: Pair.PrecisionOption
    var onUpdatePrecision: ((Pair.PrecisionOption) -> Void)?

    var body: some View {
        HStack(spacing: 0) {
            Menu {
                Picker(
                    "Precision",
                    selection: Binding(
                        get: { selectedPrecisionOption },
                        set: { onUpdatePrecision?($0) }
                    )
                ) {
                    ForEach(pair.precisionOptions) { option in
                        Text(option.label).tag(option)
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedPrecisionOption.label)
                        .font(.system(size: 13))
                        .monospacedDigit()
                    Image(systemName: "chevron.up")
                        .font(.system(size: 9, weight: .semibold))
                }
                .foregroundStyle(.secondary)
                .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)

            Spacer()
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
    }
}

#Preview {
    BookFooterView(
        pair: .btc_usd,
        selectedPrecisionOption: Pair.btc_usd.defaultPrecision
    )
}
