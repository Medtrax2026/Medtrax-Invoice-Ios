//
//  SupportIssueDropdownField.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 10/03/2026.
//

import SwiftUI

struct SupportIssueDropdownField: View {
    let title: String
    @Binding var text: String

    private let options: [String] = [
        "Invoice Issue",
        "Billing Issue",
        "Subscription Issue",
        "Technical Issue",
        "Other"
    ]

    @State private var isShowingMenu = false

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundStyle(.appBlack)

            HStack {
                Text(trimmedText.isEmpty ? "Select" : trimmedText)
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(trimmedText.isEmpty ? .appGray : .appBlack)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.appBlack)
                    .rotationEffect(.degrees(isShowingMenu ? 180 : 0))
            }
            .padding(.horizontal, 18)
            .frame(height: 72)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.lightGray, lineWidth: 1)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white)
                    )
            )
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isShowingMenu.toggle()
                }
            }

            if isShowingMenu {
                VStack(spacing: 0) {
                    ForEach(Array(options.enumerated()), id: \.element) { index, option in
                        Button {
                            text = option
                            closeMenu()
                        } label: {
                            HStack {
                                Text(option)
                                    .font(.sfRounded(size: 14, weight: .regular))
                                    .foregroundStyle(.appBlack)

                                Spacer()

                                Image(systemName: trimmedText == option ? "circle.inset.filled" : "circle")
                                    .foregroundStyle(.appBlue)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 18)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if index != options.count - 1 {
                            Divider().opacity(0.2)
                        }
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 6)
                )
            }
        }
        .zIndex(isShowingMenu ? 999 : 0)
    }

    private func closeMenu() {
        withAnimation(.easeInOut(duration: 0.15)) {
            isShowingMenu = false
        }
    }
}
