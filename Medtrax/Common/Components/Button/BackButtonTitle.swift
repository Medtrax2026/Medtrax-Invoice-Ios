//
//  BackButtonTitle.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 10/03/2026.
//

import SwiftUI

struct BackButtonTitle: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let title: String
    
    var body: some View {
        HStack {
            Button(action: dismiss.callAsFunction) {
                HStack {
                    Image(.backArrow)
                        .resizable()
                        .frame(width: 15, height: 15)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 20, height: 20)
                    
                    Text(title)
                        .font(.sfRounded(size: 20, weight: .semibold))
                        .foregroundStyle(.appBlack)
                }
            }
            
            Spacer()
        }
    }
}
