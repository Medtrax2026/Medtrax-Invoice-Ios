//
//  DismissKeyboardOnTapOrDrag.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 10/03/2026.
//



import SwiftUI

// Call UIKit’s resignFirstResponder
#if canImport(UIKit)
extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                   to: nil, from: nil, for: nil)
    }
}
#endif

/// Dismisses the keyboard when the user taps or drags anywhere on the view.
struct DismissKeyboardOnTapOrDrag: ViewModifier {
    func body(content: Content) -> some View {
        content
            // Tap anywhere
            .simultaneousGesture(
                TapGesture().onEnded { UIApplication.shared.endEditing() }
            )
            // Also dismiss as soon as the user starts dragging/scrolling
//            .simultaneousGesture(
//                DragGesture(minimumDistance: 1).onChanged { _ in
//                    UIApplication.shared.endEditing()
//                }
//            )
    }
}

extension View {
    /// Apply to any container view to dismiss keyboard on outside interactions.
    func dismissKeyboardOnTap() -> some View {
        modifier(DismissKeyboardOnTapOrDrag())
    }
}
