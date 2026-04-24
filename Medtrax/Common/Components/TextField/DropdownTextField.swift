//
//  DropdownTextField.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 04/03/2026.
//

import SwiftUI

struct DropdownTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let options: [String]
    var errorText: String? = nil
    var onTextChanged: ((String) -> Void)? = nil
    
    var focusID: AnyHashable? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    @State private var isShowingMenu = false
    @State private var showCustomInput = false
    @State private var customText = ""
    
    @FocusState private var isCustomFieldFocused: Bool
    
    private let otherOption = "Other"
    
    private var hasOtherOption: Bool {
        options.contains(otherOption)
    }
    
    private var standardOptions: [String] {
        options.filter { $0 != otherOption }
    }
    
    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var isCustomSelected: Bool {
        hasOtherOption && !trimmedText.isEmpty && !standardOptions.contains(trimmedText)
    }
    
    private var customTextBinding: Binding<String> {
        $customText
    }
    
    private var borderColor: Color {
        if let errorText, !errorText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .appRed
        }
        
        if let focusID, let focusedField, focusedField.wrappedValue == focusID {
            return .appBlue
        }
        
        if isCustomFieldFocused {
            return .appBlue
        }
        return .lightGray
    }
    
    private var customInputBaseField: some View {
        TextField(placeholder, text: customTextBinding)
            .customTextFieldStyle(size: 14, weight: .regular)
            .submitLabel(.done)
            .onSubmit {
                commitCustomValue()
            }
            .keyboardDoneToolbar {
                commitCustomValue()
            }
    }
    
    @ViewBuilder
    private var customInputField: some View {
        if let focusedField, let focusID {
            customInputBaseField
                .focused(focusedField, equals: focusID)
        } else {
            customInputBaseField
                .focused($isCustomFieldFocused)
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundStyle(.appBlack)
            
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isShowingMenu.toggle()
                    
                    if isShowingMenu {
                        if isCustomSelected {
                            showCustomInput = true
                            customText = text
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                requestCustomFocus()
                            }
                        } else {
                            showCustomInput = false
                            customText = ""
                            clearCustomFocus()
                        }
                    } else {
                        showCustomInput = false
                        customText = ""
                        clearCustomFocus()
                    }
                }
            } label: {
                HStack {
                    Text(text.isEmpty ? placeholder : text)
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(text.isEmpty ? .appGray : .appBlack)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .foregroundStyle(.appBlack)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 21)
            .frame(height: 59)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            
            if isShowingMenu {
                VStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        Button {
                            handleSelection(option)
                        } label: {
                            HStack {
                                Text(option)
                                    .font(.sfRounded(size: 14, weight: .regular))
                                    .foregroundStyle(.appBlack)
                                    .minimumScaleFactor(0.85)
                                
                                Spacer()
                                
                                Image(systemName: isSelected(option) ? "circle.inset.filled" : "circle")
                                    .foregroundStyle(.appBlue)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 18)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        
                        if option != options.last || showCustomInput {
                            Divider().opacity(0.2)
                        }
                    }
                    
                    if showCustomInput {
                        HStack(spacing: 10) {
                            customInputField
                            
                            Button {
                                commitCustomValue()
                            } label: {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(
                                        customText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? .gray : .appBlue
                                    )
                            }
                            .disabled(customText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 16)
                        .frame(height: 59)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.appBlue, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 6)
                )
            }
            
            if let errorText, !errorText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(errorText)
                    .font(.sfRounded(size: 13, weight: .regular))
                    .foregroundStyle(.appRed)
            }
        }
        .id(focusID)
        .onChange(of: text) { _, newValue in
            onTextChanged?(newValue)
        }
    }
    
    private func isSelected(_ option: String) -> Bool {
        if hasOtherOption && option == otherOption {
            return showCustomInput || isCustomSelected
        }
        return trimmedText == option && !showCustomInput
    }
    
    private func handleSelection(_ option: String) {
        if hasOtherOption && option == otherOption {
            withAnimation(.easeInOut(duration: 0.15)) {
                showCustomInput = true
                customText = isCustomSelected ? text : ""
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                requestCustomFocus()
            }
        } else {
            text = option
            closeMenu()
        }
    }
    
    private func commitCustomValue() {
        let value = customText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else {
            isCustomFieldFocused = false
            return
        }
        
        text = value
        isCustomFieldFocused = false
        closeMenu()
    }
    
    private func closeMenu() {
        withAnimation(.easeInOut(duration: 0.15)) {
            isShowingMenu = false
            showCustomInput = false
            customText = ""
            clearCustomFocus()
        }
    }
    
    private func requestCustomFocus() {
        if let focusID, let focusedField {
            focusedField.wrappedValue = focusID
        } else {
            isCustomFieldFocused = true
        }
    }
    
    private func clearCustomFocus() {
        if let focusID, let focusedField, focusedField.wrappedValue == focusID {
            focusedField.wrappedValue = nil
        }
        isCustomFieldFocused = false
    }
}
