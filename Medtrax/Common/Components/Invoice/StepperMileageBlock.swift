//
//  StepperMileageBlock.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 13/03/2026.
//

import SwiftUI

struct StepperMileageBlock: View {
    @Binding var item: InvoiceLineItem
    let showDescription: Bool
    var removeCallBack: (() -> Void)?
    var isHorizontal: Bool = false
    
    var rowIndex: Int? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    private func focusID(_ field: InvoiceField) -> AnyHashable? {
        guard let rowIndex else { return nil }
        return AnyHashable(InvoiceRowFocusID(row: rowIndex, field: field))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            if showDescription {
                Text(item.description.isEmpty ? "Mileage" : item.description)
                    .font(.sfRounded(size: 14, weight: .medium))
                    .foregroundColor(.appBlue)
            }
            if isHorizontal {
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text("Total Miles")
                            .font(.sfRounded(size: 14, weight: .medium))
                        
                        
                        if let removeCallBack {
                            RemoveButton(callBack: removeCallBack)
                        }
                        
                        InvoiceInlineStepperField(
                            value: Binding(
                                get: { item.mileage.miles },
                                set: { newVal in
                                    var m = item.mileage
                                    m.miles = newVal
                                    item.mileage = m//(m.miles == 0 && m.ratePerMile == 0) ? nil : m
                                }
                            ),
                            isInteger: false,
                            focusID: focusID(.totalMiles), // UPDATED
                            focusedField: focusedField
                        )
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Rate Per Mile")
                            .font(.sfRounded(size: 14, weight: .medium))
                        
                        InvoiceInlineStepperField(
                            value: Binding(
                                get: { item.mileage.ratePerMile },
                                set: { newVal in
                                    var m = item.mileage
                                    m.ratePerMile = newVal
                                    item.mileage = m//(m.miles == 0 && m.ratePerMile == 0) ? nil : m
                                }
                            ),
                            isInteger: false,
                            focusID: focusID(.ratePerMile), // UPDATED
                            focusedField: focusedField
                        )
                    }
                }
            }
            else {
                HStack {
                    Text("Total Miles")
                        .font(.sfRounded(size: 14, weight: .medium))
                    
                    Spacer()
                    
                    if let removeCallBack {
                        RemoveButton(callBack: removeCallBack)
                    }
                }
                
                InvoiceInlineStepperField(
                    value: Binding(
                        get: { item.mileage.miles },
                        set: { newVal in
                            var m = item.mileage
                            m.miles = newVal
                            item.mileage = m//(m.miles == 0 && m.ratePerMile == 0) ? nil : m
                        }
                    ),
                    isInteger: false,
                    focusID: focusID(.totalMiles), // UPDATED
                    focusedField: focusedField
                )
                
                Text("Rate Per Mile")
                    .font(.sfRounded(size: 14, weight: .medium))
                
                InvoiceInlineStepperField(
                    value: Binding(
                        get: { item.mileage.ratePerMile },
                        set: { newVal in
                            var m = item.mileage
                            m.ratePerMile = newVal
                            item.mileage = m//(m.miles == 0 && m.ratePerMile == 0) ? nil : m
                        }
                    ),
                    isInteger: false,
                    focusID: focusID(.ratePerMile), // UPDATED
                    focusedField: focusedField
                )
            }
            
            Text("2024 IRS standard rate: $0.67/mile")
                .font(.sfRounded(size: 12, weight: .regular))
                .foregroundColor(.appGray)
        }
    }
}
