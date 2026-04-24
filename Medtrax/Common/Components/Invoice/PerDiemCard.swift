//
//  PerDiemCard.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 13/03/2026.
//

import SwiftUI

struct PerDiemCard: View {
    
    @Binding var lineItem: InvoiceLineItem
    
    let showDescription: Bool
    
    var removeCallBack: (() -> Void)?
    
    var body: some View {
        let itemSubtotal = lineItem.perDiemAmount

        VStack(alignment: .leading, spacing: 12) {

            StepperPerDiemBlock(showDescription: showDescription, item: $lineItem, removeCallBack: removeCallBack)

            HStack {
                Text("Subtotal")
                    .font(.sfRounded(size: 14, weight: .semibold))
                Spacer()
                Text(String(format: "$%.2f", itemSubtotal))
                    .font(.sfRounded(size: 14, weight: .semibold))
            }
            .padding(.top, 6)
        }
        .dismissKeyboardOnTap()
        .padding(16)
        .background(Color.lightGray.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 18)

    }
}
