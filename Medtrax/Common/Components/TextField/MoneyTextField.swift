//
//  MoneyTextField.swift
//  Medtrax
//
//  Created by Hammad on 07/03/2026.
//

import SwiftUI

struct MoneyTextField: View {
    
    let title: String
    @Binding var value: Double
    var isRequired: Bool = false
    var showValidation: Bool = false
    var minHeight: CGFloat = 58
    
    var focusID: AnyHashable? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    @State private var text: String = ""
    
    private var hasError: Bool {
        isRequired && showValidation && value <= 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 0) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.appBlack)
                
                if isRequired {
                    Text("*")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.appBlack)
                } else {
                    Text(" (Optional)")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(Color.appBlack.opacity(0.75))
                }
            }
            
            HStack(spacing: 1) {
                Text("$")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.appBlack)
                
                moneyField
            }
            .padding(.horizontal, 18)
            .frame(height: minHeight)
            .roundedFieldContainer(
                cornerRadius: 16,
                backgroundColor: .white,
                strokeColor: hasError ? .appRed : Color.black.opacity(0.06),
                lineWidth: hasError ? 1.2 : 1
            )
            .id(focusID)
            .onAppear {
                if value > 0, text.isEmpty {
                    if value.truncatingRemainder(dividingBy: 1) == 0 {
                        text = String(Int(value))
                    } else {
                        text = String(value)
                    }
                }
            }
            .onChange(of: value) { _, newVal in
                if newVal > 0 {
                    let newText = String(newVal)
                    if text != newText {
                        if newVal.truncatingRemainder(dividingBy: 1) == 0 {
                            text = String(Int(newVal))
                        } else {
                            text = newText
                        }
                    }
                } else if newVal == 0 && !text.isEmpty {
                    text = ""
                }
            }
            
            Text("Required*")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.appRed)
                .opacity(hasError ? 1 : 0)
                .frame(height: 16)
        }
    }
    
    private var moneyTextBinding: Binding<String> {
        Binding(
            get: { text },
            set: { newVal in
                let cleaned = newVal
                    .replacingOccurrences(of: ",", with: ".")
                    .filter { "0123456789.".contains($0) }
                text = cleaned
                value = Double(cleaned) ?? 0
            }
        )
    }
    
    private var moneyFieldBase: some View {
        TextField(
            "",
            text: moneyTextBinding,
            prompt: Text("0").foregroundColor(Color.appGray.opacity(0.65))
        )
        .keyboardType(.decimalPad)
        .customTextFieldStyle(size: 15, weight: .medium)
    }
    
    @ViewBuilder
    private var moneyField: some View {
        if let focusedField, let focusID {
            moneyFieldBase
                .focused(focusedField, equals: focusID)
        } else {
            moneyFieldBase
        }
    }
}
