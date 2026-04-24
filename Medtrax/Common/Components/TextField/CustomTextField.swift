//
//  CustomTextfield.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI

struct CustomTextField<FieldID: Hashable>: View {
    
    var title: String
    var placeholder: String
    @Binding var text: String
    var placeholderColor: Color = .appGray
    var contentType: UITextContentType? = nil
    var keyboardType: UIKeyboardType = .default
    var isDisabled = false
    
    var field: FieldID
    var focusedField: FocusState<AnyHashable?>.Binding
    var errorText: String? = nil
    private var borderColor: Color {
        if errorText != nil { return .appRed }
        if isFocused { return .appBlue }
        return .lightGray
    }
    var submitLabel: SubmitLabel = .next
    
    private var focusID: AnyHashable {
        AnyHashable(field)
    }
    
    private var isFocused: Bool {
        focusedField.wrappedValue == focusID
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundStyle(.appBlack)
            
            ZStack(alignment: .leading) {
                
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .onTapGesture {
                        focusedField.wrappedValue = field
                    }
                    .frame(height: 56)
                
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(placeholderColor)
                        .font(.sfRounded(size: 14, weight: .regular))
                        .padding(.horizontal, 12)
                }
                
                TextField("", text: $text)
                    .focused(focusedField, equals: field)
                    .submitLabel(submitLabel)
                    .textContentType(contentType)
                    .keyboardType(keyboardType)
                    .frame(maxHeight: .infinity, alignment: .center)
                    .disabled(isDisabled)
                    .opacity(isDisabled ? 0.4 : 1)
                    .padding(.horizontal, 12)
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
            .frame(height: 56)
            
            
            if let errorText {
                Text(errorText)
                    .font(.sfRounded(size: 13, weight: .regular))
                    .foregroundStyle(.appRed)
            }
        }
        .id(focusID)
    }
}

struct CustomSecureField<FieldID: Hashable>: View {
    
    var title: String
    var placeholder: String
    @Binding var text: String
    var placeholderColor: Color = .appGray
    @State private var showPassword = false
    
    var field: FieldID
    var focusedField: FocusState<AnyHashable?>.Binding
    var errorText: String? = nil
    
    private var borderColor: Color {
        if errorText != nil { return .appRed }
        if isFocused { return .appBlue }
        return .lightGray
    }
    var submitLabel: SubmitLabel = .done
    
    private var focusID: AnyHashable {
        AnyHashable(field)
    }
    
    private var isFocused: Bool {
        focusedField.wrappedValue == focusID
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundStyle(.appBlack)
            
            ZStack(alignment: .leading) {
                
                Color.white
                    .contentShape(Rectangle()) // UPDATED: make full area tappable
                    .onTapGesture {
                        focusedField.wrappedValue = field // UPDATED: set shared focused field directly
                    }
                
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(placeholderColor)
                        .font(.sfRounded(size: 14, weight: .regular))
                }
                HStack {
                    Group {
                        if showPassword {
                            TextField("", text: $text)
                                .focused(focusedField, equals: field)
                                .textContentType(.password)
                                .autocorrectionDisabled(true)
                                .textInputAutocapitalization(.never)
                                .submitLabel(submitLabel)
                        } else {
                            SecureField("", text: $text)
                                .textContentType(.password)
                                .focused(focusedField, equals: field)
                                .submitLabel(submitLabel)
                        }
                    }
                    
                    Button { showPassword.toggle() } label: {
                        Group {
                            if showPassword {
                                Image(.eye)
                                    .resizable()
                            }
                            else {
                                Image(systemName: "eye.slash")
                                    .resizable()
                                    .renderingMode(.template)
                                    .foregroundStyle(.appGray)
                            }
                        }
                        .frame(width: 22, height: 22)
                    }
                    .padding(.trailing, 4)
                }
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1)
            )
            .frame(height: 56)
            .id(focusID)
            
            if let errorText {
                Text(errorText)
                    .font(.sfRounded(size: 13, weight: .regular))
                    .foregroundStyle(.appRed)
            }
        }
    }
}
