//
//  InvoiceInlineStepperField.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import SwiftUI

struct InvoiceInlineStepperField: View {
    @Binding var value: Double
    let isInteger: Bool
    
    var focusID: AnyHashable? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    var body: some View {
        HStack(spacing: 0) {
            valueField
            
            Rectangle()
                .fill(Color.black.opacity(0.06))
                .frame(width: 1, height: 36)
            
            VStack(spacing: 0) {
                Button { value += 1 } label: {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.appGray)
                        .frame(width: 44, height: 28)
                }
                .buttonStyle(.plain)
                
                Button { value = max(0, value - 1) } label: {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.appGray)
                        .frame(width: 44, height: 28)
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.stroke, lineWidth: 1)
        )
        .frame(height: 56)
        .id(focusID)
    }
    
    private var valueTextBinding: Binding<String> {
        Binding(
            get: {
                if value == 0 { return "" }
                if isInteger { return String(Int(value)) }
                return String(format: "%.2f", value)
            },
            set: { t in
                let cleaned = t
                    .replacingOccurrences(of: ",", with: ".")
                    .filter { "0123456789.".contains($0) }
                
                if cleaned.isEmpty {
                    value = 0
                    return
                }
                
                if isInteger {
                    value = Double(Int(cleaned) ?? 0)
                } else {
                    value = Double(cleaned) ?? 0
                }
            }
        )
    }
    
    private var valueFieldBase: some View {
        TextField(
            "",
            text: valueTextBinding,
            prompt: Text("0").foregroundColor(Color.appGray.opacity(0.65))
        )
        .keyboardType(.decimalPad)
        .customTextFieldStyle(size: 15, weight: .medium)
        .padding(.horizontal, 16)
        .frame(height: 56)
    }
    
    @ViewBuilder
    private var valueField: some View {
        if let focusedField, let focusID {
            valueFieldBase
                .focused(focusedField, equals: focusID)
        } else {
            valueFieldBase
        }
    }
}
