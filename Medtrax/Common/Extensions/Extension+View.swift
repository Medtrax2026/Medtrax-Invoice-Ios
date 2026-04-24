//
//  Extension+View.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 17/03/2026.
//


import SwiftUI

public func focusID<T: Hashable>(_ value: T) -> AnyHashable {
    AnyHashable(value)
}

extension View {
    
    func customTextFieldStyle(
        size: CGFloat = 15,
        weight: Font.Weight = .medium
    ) -> some View {
        self
            .font(.sfRounded(size: size, weight: weight))
            .foregroundStyle(.appBlack)
    }
    
    func keyboardDoneToolbar(
        action: @escaping () -> Void
    ) -> some View {
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    action()
                }
            }
        }
    }
    
    func roundedFieldContainer(
        cornerRadius: CGFloat = 16,
        backgroundColor: Color = .white,
        strokeColor: Color = Color.black.opacity(0.06),
        lineWidth: CGFloat = 1
    ) -> some View {
        self
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(strokeColor, lineWidth: lineWidth)
            )
    }
        
    func focusSubmitNavigation(
        focusedField: FocusState<AnyHashable?>.Binding,
        order: [AnyHashable]
    ) -> some View {
        self.onSubmit {
            guard let current = focusedField.wrappedValue else {
                focusedField.wrappedValue = nil
                return
            }
            
            guard let currentIndex = order.firstIndex(of: current) else {
                focusedField.wrappedValue = nil
                return
            }
            
            let nextIndex = order.index(after: currentIndex)
            focusedField.wrappedValue = nextIndex < order.endIndex ? order[nextIndex] : nil
        }
    }
}
