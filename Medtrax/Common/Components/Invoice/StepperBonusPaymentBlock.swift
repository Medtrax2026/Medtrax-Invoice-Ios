//
//  StepperBonusPaymentBlock.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 16/03/2026.
//

import SwiftUI

struct StepperBonusPaymentBlock: View {
    @Binding var item: InvoiceLineItem
    let showDescription: Bool
    var removeCallBack: (() -> Void)?
    
    var rowIndex: Int? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    private func focusID(_ field: InvoiceField) -> AnyHashable? {
        guard let rowIndex else { return nil }
        return AnyHashable(InvoiceRowFocusID(row: rowIndex, field: field))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            if showDescription {
                Text(item.description.isEmpty ? "Bonus Payment" : item.description)
                    .font(.sfRounded(size: 14, weight: .medium))
                    .foregroundColor(.appBlue)
            }
            
            HStack {
                Text("Bonus")
                    .font(.sfRounded(size: 14, weight: .medium))
                
                Spacer()
                
                if let removeCallBack {
                    RemoveButton(callBack: removeCallBack)
                }
            }

            InvoiceInlineStepperField(
                value: Binding(
                    get: { item.bonusPayment },
                    set: { newValue in
                        item.bonusPayment = max(0, newValue)
                    }
                ),
                isInteger: false,
                focusID: focusID(.bonus), // UPDATED
                focusedField: focusedField
            )
        }
    }
}
