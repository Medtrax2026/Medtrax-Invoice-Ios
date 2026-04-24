//
//  SplashScreen.swift
//  MedTrax
//
//  Created by Hadi on 24/02/2026.
//

import SwiftUI

struct SplashScreen: View {
    
    @AppStorage("splashScreenCompleted") var splashScreenCompleted = false
    
    var body: some View {
        VStack {
            Image(.appLogoBlue)
                .padding(.top, 18)
                .padding(.bottom, 15)
            
            ZStack {
                Image(.mobile)
                
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            LinearGradient(gradient: Gradient(stops: [
                                .init(color: .white.opacity(0.2), location: 0.0),
                                .init(color: .white.opacity(0.4), location: 0.1),
                                .init(color: .white.opacity(0.6), location: 0.2),
                                .init(color: .white, location: 0.3)
                            ]), startPoint: .top, endPoint: .bottom))
                        .frame(height: .height * 0.419)
                    VStack {
                        Group {
                            Text("Invoice. ")
                                .font(.sfRounded(size: 35, weight: .medium))
                                .foregroundStyle(.appBlack)
                            
                            + Text("Simplified.")
                                .font(.sfRounded(size: 35, weight: .bold))
                                .foregroundStyle(.appBlue)
                        }
                        
                        .padding(.bottom, 10)
                        
                        Text("Built for Clinicians.")
                            .font(.sfRounded(size: 20, weight: .regular))
                            .foregroundStyle(.appGray)
                            .padding(.bottom, 20)
                        
                        AppButton(text: "Create Your First Invoice", image: .arrowRight, isLoading: false,  action: { splashScreenCompleted = true })
                            .padding(.bottom, 30)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                    .padding(.horizontal, 20)
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .ignoresSafeArea(edges: .bottom)
            }
        }
    }
}
