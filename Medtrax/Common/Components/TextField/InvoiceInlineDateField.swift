//
//  InvoiceInlineDateField.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import SwiftUI

struct InvoiceInlineDateField: View {
    let title: String
    @Binding var date: Date

    private let isPresented: Binding<Bool>?
    private let autoCloseOnSelection: Bool
    private let onDateSelected: (() -> Void)?

    @State private var showInternal = false

    init(
        title: String,
        date: Binding<Date>,
        isPresented: Binding<Bool>? = nil,
        autoCloseOnSelection: Bool = false,
        onDateSelected: (() -> Void)? = nil
    ) {
        self.title = title
        self._date = date
        self.isPresented = isPresented
        self.autoCloseOnSelection = autoCloseOnSelection
        self.onDateSelected = onDateSelected
    }

    private var showBinding: Binding<Bool> {
        isPresented ?? $showInternal
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundColor(.appBlack)

            Button {
                showBinding.wrappedValue = true
            } label: {
                HStack {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .font(.sfRounded(size: 15, weight: .medium))
                        .foregroundColor(.appGray)

                    Spacer()

                    Image(.calendar)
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
        }
        .sheet(isPresented: showBinding, onDismiss: {
            if autoCloseOnSelection {
                onDateSelected?()
            }
        }, content: {
            VStack(spacing: 0) {
                Text(title)
                    .font(.sfRounded(size: 18, weight: .semibold))
                    .foregroundColor(.appBlack)
                    .padding(.top, 48)
//                    .padding(.bottom, 8)

                DatePicker("", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding()

                Button("Done") {
                    showBinding.wrappedValue = false
                }
                .padding(.bottom, 18)
            }
            .presentationDetents([.fraction(0.65)])
        })
    }
}
