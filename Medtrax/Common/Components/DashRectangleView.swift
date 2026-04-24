//
//  DashRectangleView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 10/03/2026.
//

import SwiftUI

struct DashRectangleView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Group {
                Text("Attach Screenshot ")
                
                + Text("(Optional)")
                    .font(.sfRounded(size: 14, weight: .light))
            }
            .font(.sfRounded(size: 14, weight: .medium))
            .foregroundStyle(.appBlack)
            
            ZStack {
                // The light blue background
                Color.appBlue.opacity(0.04)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // The Icon
                Image(.gallery)
                
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(style: StrokeStyle(lineWidth: 3, dash: [10]))
                    .foregroundColor(.appBlue)
            )
        }
    }
}
