//
//  SettingSections.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 06/03/2026.
//

import SwiftUI

struct SettingsSection<Content: View>: View {
    
    var title: String
    
    let content: Content
    
    init(title: String ,@ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        Section {
            VStack(alignment: .leading ,spacing: 10) {
                Text(title)
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(.appGray)
                    .padding(.bottom, 10)
                
                content
            }
        }
    }
}

struct SettingRow: View {
    
    var icon: ImageResource
    var text: String
    var isTextRed: Bool = false
    var isDeleteButton: Bool = false
    var action: () -> Void
    
    var body: some View {
        VStack {
            Button(action: action) {
                HStack(spacing: 12) {
                    if isDeleteButton {
                        Image(icon)
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 20, height: 20)
                            .foregroundStyle(.appRed)
                    }
                    else {
                        Image(icon)
                    }
                    
                    Text(text)
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(isTextRed ? .appRed : .appBlack)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .frame(width: 12, height: 12)
                        .foregroundStyle(.appBlack)
                    
                }
                .padding(.vertical, 18)
                .padding(.horizontal, 20)
                .clipShape(Rectangle())
            }
            
            Divider()
        }
    }
}
