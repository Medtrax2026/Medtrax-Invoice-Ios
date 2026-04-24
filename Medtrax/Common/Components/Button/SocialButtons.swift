//
//  SocialButtons.swift
//  MedTrax
//
//  Created by Hadi on 26/02/2026.
//

import SwiftUI

struct SocialButtons: View {
    
    var text: String
    var image: ImageResource
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(image)
                
                Text(text)
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(.appBlack)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 17)
            .padding(.horizontal, 30)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.lightGray)
            )
            
        }
    }
}
