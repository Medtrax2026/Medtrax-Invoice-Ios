//
//  ClientRow.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//
import SwiftUI

struct ClientRow: View {
    let client: Client
    let isFirst: Bool
    let isLast: Bool
    var isSelected: Bool = false
    let isPreviousRowSelected: Bool
    let onTap: () -> Void

    private var shouldShowTopDivider: Bool {
        !isFirst && !isSelected && !isPreviousRowSelected
    }

    private var shouldShowBottomDivider: Bool {
        isLast && !isSelected
    }
    var body: some View {
        VStack(spacing: 0) {
            if shouldShowTopDivider {
                Divider()
                    .padding(.leading, 18)
                    .padding(.trailing, 8)
            }
            
            Button(action: onTap) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 9) {
                        Text(client.name)
                            .font(.sfRounded(size: 16, weight: .semibold))
                            .foregroundColor(Color.appBlack)

                        HStack(alignment: .bottom, spacing: 6) {
                            if let contactPerson = client.contactPerson, !contactPerson.isEmpty {
                                Text(contactPerson)
                                    .font(.sfRounded(size: 14, weight: .medium))
                                    .foregroundColor(Color.appBlue)
                            }

                            if let email = client.email, !email.isEmpty {
                                if let contactPerson = client.contactPerson, !contactPerson.isEmpty {
                                    Circle()
                                        .fill(Color.appGray)
                                        .frame(width: 4, height: 4)
                                        .offset(y: -4)
                                }

                                Text(email)
                                    .font(.sfRounded(size: 14, weight: .regular))
                                    .foregroundColor(Color.appGray)
                                    .lineLimit(1)
                            }
                        }
                    }

                    Spacer(minLength: 0)

                    if let phone = client.phone, !phone.isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 14, weight: .semibold))

                            Text(phone)
                                .font(.sfRounded(size: 14, weight: .medium))
                        }
                        .foregroundColor(Color.appBlue)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
            }
            .buttonStyle(ClientRowButtonStyle(isSelected: isSelected))

            if shouldShowBottomDivider {
                Divider()
                    .padding(.leading, 18)
                    .padding(.trailing, 8)
            }
        }
    }
}

private struct ClientRowButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(backgroundColor(isPressed: configuration.isPressed))
            )
    }

    private func backgroundColor(isPressed: Bool) -> Color {
        if isSelected { return Color.lightBlue.opacity(0.15) }
        if isPressed { return Color.lightBlue.opacity(0.15) }
        return Color.white
    }
}
