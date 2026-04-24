//
//  RemoveButton.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 13/03/2026.
//

import SwiftUI

struct RemoveButton: View {
    
    let callBack: () -> Void
    
    var body: some View {
        Button(action: callBack, label: {
            HStack(spacing: 6) {
                Image(.remove)
                Text("Remove")
                    .font(.sfRounded(size: 12, weight: .medium))
            }
            .foregroundColor(.appRed)
        })
        .buttonStyle(.plain)
    }
}
