//
//  CustomPopUp.swift
//  MedTrax
//
//  Created by Hadi on 25/02/2026.
//

import SwiftUI

struct CustomPopUp: View {
    
    let value: CustomPopupCase
    var buttonAction: () -> Void
    
    var body: some View {
        VStack {
            ZStack(alignment: .center) {
                Image(.bgDots)
                
                Image(.checkmarkCircle)
            }
            .padding(.vertical, 10)
            
            Group {
                Text(value.text)
                    .foregroundStyle(.appBlack)
                
                + Text(value.highlightText)
                    .foregroundStyle(.appBlue)
            }
            .font(.sfRounded(size: 30, weight: .semibold))
            .padding(.bottom, 10)
            .multilineTextAlignment(.center)
            
            Group {
                Text(value.description)
                    .font(.sfRounded(size: 14, weight: .regular))
                
                + Text(value.highlightDescription)
                    .font(.sfRounded(size: 14, weight: .semibold))
            }
            .foregroundStyle(.appGray)
            .multilineTextAlignment(.center)
            .padding(.bottom, 30)
            
            AppButton(text: value.buttonText, image: value.buttonImage, isLoading: false ,action: { buttonAction() })
                .padding(.bottom, 30)
        }
        .padding(.horizontal, 30)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
        )
    }
}
