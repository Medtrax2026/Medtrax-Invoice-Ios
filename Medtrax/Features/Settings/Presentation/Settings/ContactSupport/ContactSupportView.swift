//
//  ContactSupportView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 10/03/2026.
//

import SwiftUI

struct ContactSupportView: View {
    
    @State private var selectedIssueType: String = ""
    @State var notes = ""
    
    var body: some View {
        AppBackgroundView {
            ZStack {
                VStack {
                    BackButtonTitle(title: "Contact Support")
                        .padding(.bottom, 30)
                    
                    VStack(alignment: .leading ,spacing: 10) {
                        SupportIssueDropdownField(
                            title: "Select Issue Type",
                            text: $selectedIssueType
                        )
                        .padding(.bottom, 10)
                        
                        FormTextField(
                            title: "Have a question about invoices, billing, or your subscription? Our support team is here to help.",
                            placeholder: "Describe your issue...",
                            text: $notes,
                            showOptionalText: false,
                            axis: .vertical,
                            minHeight: 120
                        )
                        .padding(.bottom, 10)
                        
                        DashRectangleView()
                        
                        Text("We’ll respond to your registered email within 24 hours.")
                            .font(.sfRounded(size: 12, weight: .regular))
                            .foregroundStyle(.appGray)
                    }
                    
                    Spacer()
                    
                    AppButton(text: "Send Support Request", image: .arrowRight, action: {})
                        .padding(.horizontal, 30)
                }
                .padding(.horizontal, 30)
            }
        }
    }
}
