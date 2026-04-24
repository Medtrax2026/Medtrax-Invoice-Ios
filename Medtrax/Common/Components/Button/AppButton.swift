//
//  AppButton.swift
//  MedTrax
//
//  Created by Hadi on 24/02/2026.
//

import SwiftUI

struct AppButton: View {
    
    var text: String
    var image: ImageResource
    var isLoading: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ButtonLoader(loaderColor: .white, size: 20, lineWidth: 3)
                } else {
                    Text(text)
                        .font(.sfRounded(size: 20, weight: .medium))
                    
                    Image(image)
                }
            }
            .frame(maxWidth: .infinity)
            .foregroundStyle(.white)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.appBlue, .lightBlue],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
            )
        }
        .frame(height: 56)
        .disabled(isLoading)
    }
}
