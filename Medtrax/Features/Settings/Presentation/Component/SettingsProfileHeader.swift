//
//  SettingsProfileHeader.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 05/03/2026.
//

import SwiftUI

struct SettingsProfileHeader: View {
    
    var userName: String
    
    var userEmail: String
    
    var subscriptionPlan: String
    
    var subDescription: String
    
    var selectedImage: UIImage?
    
    var imageUrl: String?
    
    var manageSubAction: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 20) {
                ZStack {
                    Image(.profileImageBG)
                    
                    CircleImageView(size: 47, selectedImage: selectedImage, imageUrl: imageUrl)
                }
                
                VStack(alignment: .leading ,spacing: 3) {
                    Text(userName)
                        .font(.sfRounded(size: 20, weight: .semibold))
                        .foregroundStyle(.appBlue)
                    
                    Text(userEmail)
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(.appGray)
                }
                
                Spacer()
            }
            .padding(13)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.appBlue.opacity(0.1))
            )
            
            VStack(alignment: .leading) {
                HStack {
                    Image(.crown)
                        .padding(10)
                        .background(
                            Circle().foregroundStyle(.white)
                        )
                    
                    VStack(alignment: .leading ,spacing: 3) {
                        Text(subscriptionPlan)
                            .font(.sfRounded(size: 20, weight: .semibold))
                        
                        Text(subDescription)
                            .font(.sfRounded(size: 12, weight: .regular))
                            
                    }
                    .foregroundStyle(.white)
                }
                .padding(.bottom, 20)
                
                
                Button(action: manageSubAction) {
                    Text("Manage Subscription")
                        .font(.sfRounded(size: 16, weight: .medium))
                        .foregroundStyle(.appBlue)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .foregroundStyle(.white)
                        )
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(colors: [.appBlue, .lightBlue], startPoint: .leading, endPoint: .trailing)
                    )
            )
        }
    }
}
