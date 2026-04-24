//
//  FormTextField.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import SwiftUI

struct FormTextField: View {
    
    let title: String
    let placeholder: String
    @Binding var text: String
    var isRequired: Bool = false
    var showOptionalText: Bool = true
    var showValidation: Bool = false
    var keyboardType: UIKeyboardType = .default
    var axis: Axis = .horizontal
    var minHeight: CGFloat = 58
    var errorText: String? = nil
    
    var focusID: AnyHashable? = nil
    var focusedField: FocusState<AnyHashable?>.Binding? = nil
    
    private var hasError: Bool {
        isRequired && showValidation && !Validation.required(text)
    }
    
    private var textBinding: Binding<String> {
        $text
    }
    
    private var promptText: Text {
        Text(placeholder)
            .foregroundColor(Color.appGray.opacity(0.65))
    }
    
    private var strokeColor: Color {
        hasError ? .appRed : Color.black.opacity(0.06)
    }
    
    private var strokeLineWidth: CGFloat {
        hasError ? 1.2 : 1
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 0) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.appBlack)
                
                if isRequired {
                    Text("*")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.appBlack)
                } else if showOptionalText {
                    Text(" (Optional)")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(Color.appBlack.opacity(0.75))
                }
            }
            
            if axis == .vertical {
                ZStack(alignment: .topLeading) {
                    if text.isEmpty {
                        promptText
                            .font(.system(size: 15, weight: .medium))
                            .padding(.top, 16)
                            .padding(.leading, 18)
                    }
                    
                    verticalEditor
                }
                .roundedFieldContainer(
                    cornerRadius: 16,
                    backgroundColor: .white,
                    strokeColor: strokeColor,
                    lineWidth: strokeLineWidth
                )
            } else {
                horizontalField
            }
            
            if let errorText = errorText, showValidation {
                Text(errorText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.appRed)
                    .frame(height: 16)
            } else {
                Text("Required*")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.appRed)
                    .opacity(hasError ? 1 : 0)
                    .frame(height: hasError ? 16 : 0)
            }
        }
        .id(focusID)
    }
    
    private var horizontalFieldBase: some View {
        TextField("", text: textBinding, prompt: promptText)
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(Color.appBlack)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(.never)
            .padding(.horizontal, 18)
            .frame(height: minHeight)
            .roundedFieldContainer(
                cornerRadius: 16,
                backgroundColor: .white,
                strokeColor: strokeColor,
                lineWidth: strokeLineWidth
            )
    }
    
    @ViewBuilder
    private var horizontalField: some View {
        if let focusedField, let focusID {
            horizontalFieldBase
                .focused(focusedField, equals: focusID)
        } else {
            horizontalFieldBase
        }
    }
    
    private var verticalEditorBase: some View {
        TextEditor(text: textBinding)
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(Color.appBlack)
            .scrollContentBackground(.hidden)
            .background(Color.clear)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(height: minHeight)
    }
    
    @ViewBuilder
    private var verticalEditor: some View {
        if let focusedField, let focusID {
            verticalEditorBase
                .focused(focusedField, equals: focusID)
        } else {
            verticalEditorBase
        }
    }
}
