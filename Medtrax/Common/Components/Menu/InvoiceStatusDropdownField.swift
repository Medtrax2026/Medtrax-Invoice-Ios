//
//  InvoiceStatusDropdownField.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 12/03/2026.
//

import SwiftUI

struct InvoiceStatusDropdownField: View {
    let isPaid: Bool
    let isDraft: Bool
    let statusChanged: (Bool) -> Void
    @Binding var isOpen: Bool

    @State private var fieldHeight: CGFloat = 0

    private let menuWidth: CGFloat = 160

    private var selectedText: String {
        isPaid ? "Paid" : "Unpaid"
    }

    private var statusColor: Color {
        if isPaid {
            return .appGreen
        } else if isDraft {
            return .appGray
        } else {
            return .appRed
        }
    }

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                isOpen.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Text(selectedText)
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)

                Image(systemName: "chevron.down")
                    .font(.sfRounded(size: 12, weight: .regular))
                    .foregroundStyle(.white)
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
                    .animation(.easeInOut(duration: 0.15), value: isOpen)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(statusColor)
            .overlay(
                RoundedRectangle(cornerRadius: 50)
                    .stroke(statusColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 50))
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear {
                            fieldHeight = geo.size.height
                        }
                        .onChange(of: geo.size.height) { _, newValue in
                            fieldHeight = newValue
                        }
                }
            )
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if isOpen {
                VStack(spacing: 0) {
                    statusRow(title: "Paid", value: true)

                    Divider().opacity(0.2)

                    statusRow(title: "Unpaid", value: false)
                }
                .frame(width: menuWidth)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 6)
                )
                .offset(y: fieldHeight + 10)
                .zIndex(10)
            }
        }
    }

    @ViewBuilder
    private func statusRow(title: String, value: Bool) -> some View {
        Button {
            statusChanged(value)
            withAnimation(.easeInOut(duration: 0.15)) {
                isOpen = false
            }
        } label: {
            HStack {
                Text(title)
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(.appBlack)
                    .lineLimit(1)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Image(systemName: isPaid == value ? "circle.inset.filled" : "circle")
                    .foregroundStyle(.appBlue)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
