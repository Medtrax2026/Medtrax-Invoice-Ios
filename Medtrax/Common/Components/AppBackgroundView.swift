//
//  AppBackgroundView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 10/03/2026.
//


import Foundation
import SwiftUI

struct AppBackgroundView<Content: View>: View {
     
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea(.all)
                .dismissKeyboardOnTap()

            // Important: keep content fixed when the keyboard shows.
            // Views can still opt back in locally if needed.
            content
                .ignoresSafeArea(.keyboard, edges: .bottom)
            
//            BackgroundTapDismissOverlay()
//                .ignoresSafeArea()
        }
        .navigationBarBackButtonHidden()
    }
}
