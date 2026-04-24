//
//  InvoiceInlineDropdownField.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import SwiftUI

struct InvoiceInlineDropdownField: View {
    let title: String
    @Binding var selection: WorkType
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundColor(.appBlack)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack {
                    Text(selection.rawValue)
                        .font(.sfRounded(size: 15, weight: .medium))
                        .foregroundColor(.appGray)
                    Spacer()
                    Image(systemName: open ? "chevron.up" : "chevron.down")
                        .foregroundColor(.appGray)
                }
                .padding(.horizontal, 14)
                .frame(height: 56)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.stroke, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if open {
                VStack(spacing: 0) {
                    ForEach(WorkType.allCases, id: \.rawValue) { t in
                        Button {
                            selection = t
                            withAnimation(.easeInOut(duration: 0.2)) { open = false }
                        } label: {
                            HStack {
                                Text(t.rawValue)
                                    .font(.sfRounded(size: 16, weight: .medium))
                                    .foregroundColor(.appBlack)
                                Spacer()
                                Image(systemName: selection == t ? "circle.inset.filled" : "circle")
                                    .foregroundColor(.appBlue)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 56)
                            .background(Color.white)
                        }
                        .buttonStyle(.plain)

                        if t != WorkType.allCases.last {
                            Divider()
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.stroke, lineWidth: 1)
                )
                .padding(.top, 10)
            }
        }
    }
}
