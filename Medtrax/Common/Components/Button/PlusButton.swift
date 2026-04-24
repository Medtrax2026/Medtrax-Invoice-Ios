//
//  PlusButton.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 13/03/2026.
//

import SwiftUI

struct PlusButton: View {
    
    let title: String
    let callBack: () -> Void
    
    var body: some View {
        Button(action: callBack, label: {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.appBlue)
                Text(title)
                    .font(.sfRounded(size: 14, weight: .medium))
                    .foregroundColor(.appBlue)
                Spacer()
            }
        })
        .buttonStyle(.plain)
        .padding(.top, 2)

    }
}
