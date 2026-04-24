//
//  ToastMsg.swift
//  MedTrax
//
//  Created by Hadi on 26/02/2026.
//

import SwiftUI

struct ToastMsg: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 16) {
                
                Text("Your password must contain:")
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(.appGray)
                
                requirement(text: "Minimum 8 characters")
                
                requirement(text: "1 uppercase letter")
                
                requirement(text: "1 number")
                
                requirement(text: "1 symbol")
                
            }
            
            Spacer()
        }
        .padding(14)

        .background(
            RoundedRectangle(cornerRadius: 14)
                .stroke(.appGreen)
                .fill(Color.appGreen.opacity(0.05))
            
        )
    }
    
    @ViewBuilder
    func requirement(text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark")
                .resizable()
                .frame(width: 12, height: 12)
            
            Text(text)
                .font(.sfRounded(size: 14, weight: .medium))
        }
        .foregroundStyle(.appGreen)
    }
}
