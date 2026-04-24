//
//  KeyboardAwareScrollView.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 17/03/2026.
//

import SwiftUI

struct KeyboardAwareScrollView<Content: View>: View {
    
    var focusedField: FocusState<AnyHashable?>.Binding
    let bottomPadding: CGFloat
    @ViewBuilder let content: (_ proxy: ScrollViewProxy) -> Content
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                content(proxy)
                    .dismissKeyboardOnTap()
                    .padding(.bottom, bottomPadding)
                    .onChange(of: focusedField.wrappedValue) { _, newField in
                        guard let newField else { return }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                proxy.scrollTo(newField, anchor: .center)
                            }
                        }
                    }
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}
