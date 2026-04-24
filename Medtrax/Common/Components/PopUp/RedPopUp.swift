
//
//  DeletePopupView.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import SwiftUI

struct RedPopUp: View {
    
    let image: ImageResource
    let title: String
    let subtitle: String
    let buttonText: String
    let onCancel: () -> Void
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(Color.appRed.opacity(0.14))
                    .frame(width: 84, height: 84)
                
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 58, height: 58)
                
                Image(image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
            }
            .padding(.top, 30)
            
            Text(title)
                .font(.sfRounded(size: 24, weight: .semibold))
                .foregroundColor(.appBlack)
                .padding(.top, 24)
            
            Text(subtitle)
                .font(.sfRounded(size: 14, weight: .regular))
                .foregroundColor(.appGray)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.horizontal, 28)
            
            HStack(spacing: 12) {
                Button {
                    onCancel()
                } label: {
                    Text("Cancel")
                        .font(.sfRounded(size: 16, weight: .medium))
                        .foregroundColor(.appRed)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.appRed, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                
                Button {
                    action()
                } label: {
                    Text(buttonText)
                        .font(.sfRounded(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.appRed)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color.appRed.opacity(0.22), radius: 10, x: 0, y: 4)
                }
            }
            .padding(.top, 28)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: 330)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}
