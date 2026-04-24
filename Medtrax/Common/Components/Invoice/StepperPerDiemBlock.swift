//
//  StepperPerDiemBlock.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 13/03/2026.
//

import SwiftUI

struct StepperPerDiemBlock: View {
    let showDescription: Bool
    @Binding var item: InvoiceLineItem
    var isHorizontal: Bool = false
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
                Text(item.description.isEmpty ? "Per Diem" : item.description)
                    .font(.sfRounded(size: 14, weight: .medium))
                    .foregroundColor(.appBlue)
            }
            if isHorizontal {
                
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text("Number Of Days")
                            .font(.sfRounded(size: 14, weight: .medium))
                        
                        
                        if let removeCallBack {
                            RemoveButton(callBack: removeCallBack)
                        }
                        
                        InvoiceInlineStepperField(
                            value: Binding(
                                get: { Double(item.perDiem?.days ?? 0) },
                                set: { newVal in
                                    var p = item.perDiem ?? PerDiem(days: 0, ratePerDay: 0)
                                    p.days = Int(newVal)
                                    item.perDiem = (p.days == 0 && p.ratePerDay == 0) ? nil : p
                                }
                            ),
                            isInteger: true,
                            focusID: focusID(.numberOfDays), // UPDATED
                            focusedField: focusedField
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Rate Per Day")
                            .font(.sfRounded(size: 14, weight: .medium))
                        
                        InvoiceInlineStepperField(
                            value: Binding(
                                get: { item.perDiem?.ratePerDay ?? 0 },
                                set: { newVal in
                                    var p = item.perDiem ?? PerDiem(days: 0, ratePerDay: 0)
                                    p.ratePerDay = newVal
                                    item.perDiem = (p.days == 0 && p.ratePerDay == 0) ? nil : p
                                }
                            ),
                            isInteger: false,
                            focusID: focusID(.ratePerDay), // UPDATED
                            focusedField: focusedField
                        )
                    }
                }
            }
            else {
                HStack {
                    Text("Number Of Days")
                        .font(.sfRounded(size: 14, weight: .medium))
                    
                    Spacer()
                    
                    if let removeCallBack {
                        RemoveButton(callBack: removeCallBack)
                    }
                }
                
                InvoiceInlineStepperField(
                    value: Binding(
                        get: { Double(item.perDiem?.days ?? 0) },
                        set: { newVal in
                            var p = item.perDiem ?? PerDiem(days: 0, ratePerDay: 0)
                            p.days = Int(newVal)
                            item.perDiem = (p.days == 0 && p.ratePerDay == 0) ? nil : p
                        }
                    ),
                    isInteger: true,
                    focusID: focusID(.numberOfDays), // UPDATED
                    focusedField: focusedField
                )
                
                Text("Rate Per Day")
                    .font(.sfRounded(size: 14, weight: .medium))
                
                InvoiceInlineStepperField(
                    value: Binding(
                        get: { item.perDiem?.ratePerDay ?? 0 },
                        set: { newVal in
                            var p = item.perDiem ?? PerDiem(days: 0, ratePerDay: 0)
                            p.ratePerDay = newVal
                            item.perDiem = (p.days == 0 && p.ratePerDay == 0) ? nil : p
                        }
                    ),
                    isInteger: false,
                    focusID: focusID(.numberOfDays), // UPDATED
                    focusedField: focusedField
                )
            }
        }
    }
}
