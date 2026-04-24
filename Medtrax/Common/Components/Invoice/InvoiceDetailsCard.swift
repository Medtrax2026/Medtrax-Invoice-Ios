//
//  InvoiceDetailsCard.swift
//  Medtrax
//
//  Created by Hammad on 09/03/2026.
//

import SwiftUI

struct InvoiceDetailsCard: View {

    @EnvironmentObject private var router: Router
    let invoice: Invoice
    let clientRepo: ClientRepository
    @State private var client: Client?
    
    var onTapLineItem: ((InvoiceLineItem) -> Void)? = nil

    var body: some View {
        VStack(spacing: 14) {
            topRefCard
            detailCard
        }
        .task {
            if let clientId = invoice.clientId {
                await self.client = try? clientRepo.fetchLocal(id: clientId)
            }
        }
    }

    // MARK: - Top gray card (INV + range)
    private var topRefCard: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.lightGray.opacity(0.60))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(.invoice)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(invoice.invoiceNumber.isEmpty ? "—" : invoice.invoiceNumber)
                    .font(.sfRounded(size: 16, weight: .medium))
                    .foregroundColor(.appBlack)
//                Text("Invoice Date: \(invoice.invoiceDateRangeText())")
                Text("Invoice Due Date: \(invoice.dueDate.shortDate())")
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundColor(.appGray)
            }

            Spacer()
        }
        .padding(14)
        .background(Color.lightGray.opacity(0.30))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .onTapGesture {
            router.pushInvoices(.invoiceEditor(mode: .quickEdit(invoice: invoice)))
        }
    }

    // MARK: - Big white invoice detail card
    private var detailCard: some View {
        VStack(alignment: .leading, spacing: 0) {

            header
                .padding(.bottom, 14)

            Divider()
                .foregroundStyle(Color.stroke).opacity(0.8)
                .padding(.bottom, 14)

            ForEach(sortedLineItems, id: \.id) { item in
                lineItemSection(item)
                    .contentShape(Rectangle())
                    .padding(.bottom, 14)
                    .onTapGesture {
                        onTapLineItem?(item)   //tapped item parent ko bhejna
                    }
            }

//            Divider()
//                .foregroundStyle(Color.stroke).opacity(0.8)
//                .padding(.bottom, 14)

            HStack {
                Text("Subtotal (All Days)")
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlack)
                Spacer()
                Text(invoice.subtotalValue.cleanMoney)
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlue)
            }

            Divider()
                .foregroundStyle(Color.stroke).opacity(0.8)
                .padding(.top, 14)

            footer
                .padding(.top, 14)
        }
        .padding(20)
        .padding(.trailing , 18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    // MARK: - Header (Provider + ref + created + client name)
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            if invoice.clientId != nil,
               let client = client {
                Text(client.name)
                    .font(.sfRounded(size: 20, weight: .semibold))
                    .foregroundColor(.appBlack)
            }
            else if let client = invoice.subClient {
                Text(client.name)
                    .font(.sfRounded(size: 20, weight: .semibold))
                    .foregroundColor(.appBlack)
            }

            if !invoice.invoiceRef.isEmpty {
                Text(invoice.invoiceRef)
                    .font(.sfRounded(size: 13, weight: .regular))
                    .foregroundColor(.appGray)
            }

            Text(invoice.createdAt.shortDate())
                .font(.sfRounded(size: 13, weight: .regular))
                .foregroundColor(.appGray)

            // ✅ Client name (same as old InvoiceHeaderCard)
        }
    }

    // MARK: - Show EVERY line item (no grouping by date)
    private var sortedLineItems: [InvoiceLineItem] {
        invoice.lineItems.sorted { $0.dateOfService < $1.dateOfService }
    }

    private func lineItemSection(_ item: InvoiceLineItem) -> some View {
        let total = item.amount + item.mileageAmount + item.perDiemAmount + item.bonusAmount

        return VStack(alignment: .leading, spacing: 10) {
            Text(item.description)
                .font(.sfRounded(size: 14, weight: .bold))
                .foregroundColor(.appBlack)
            
            Text("\(item.location ?? "")")
                .font(.sfRounded(size: 14, weight: .semibold))
                .foregroundColor(.appBlack)

            HStack {
                Text("\(item.dateOfService.shortDate()) – ")
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlack)
                + Text(item.workType.rawValue)
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlue)

                Spacer()
                Text(total.cleanMoney)
                    .font(.sfRounded(size: 16, weight: .semibold))
                    .foregroundColor(.appBlack)
            }

            // Units row (always driven by THIS item)
            if item.amount > 0 {
                lineRow(
                    left: "Units: \(item.quantity) × \(item.rate.cleanMoney) / \(item.billingUnit.rawValue)",
                    right: item.amount.cleanMoney
                )
            }

            // Mileage row (THIS item)
            let m = item.mileage
            if item.mileageAmount > 0 {
                lineRow(
                    left: "Mileage: \(Int(m.miles)) × \(m.ratePerMile.cleanMoney)",
                    right: item.mileageAmount.cleanMoney
                )
            }

            // Per diem row (THIS item)
            if let p = item.perDiem, item.perDiemAmount > 0 {
                lineRow(
                    left: "Per Diem: \(p.days) × \(p.ratePerDay.cleanMoney)",
                    right: item.perDiemAmount.cleanMoney
                )
            }
            
            if item.bonusAmount > 0 {
                 lineRow(
                     left: "Bonus Amount:",
                     right: item.bonusAmount.cleanMoney
                 )
             }

            Divider()
                .foregroundStyle(Color.stroke).opacity(0.8)
                .padding(.vertical, 8)

            HStack {
                Text("Day Total:")
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlack)
                Spacer()
                Text(total.cleanMoney)
                    .font(.sfRounded(size: 14, weight: .semibold))
                    .foregroundColor(.appBlue)
            }
            
            Divider()
                .foregroundStyle(Color.stroke).opacity(0.8)
                .padding(.vertical, 8)
        }
    }
    
    private func lineRow(left: String, right: String) -> some View {
        HStack {
            Text(left)
                .font(.sfRounded(size: 14, weight: .regular))
                .foregroundColor(.appGray)
            Spacer()
            Text(right)
                .font(.sfRounded(size: 14, weight: .regular))
                .foregroundColor(.appGray)
        }
    }

    private var footer: some View {
        VStack(spacing: 6) {
            Text("Generated with MedTrax Solutions")
                .font(.sfRounded(size: 12, weight: .medium))
                .foregroundColor(.appGray.opacity(0.85))
            Text("Simple, professional invoicing for independent\nhealthcare providers")
                .font(.sfRounded(size: 11, weight: .regular))
                .foregroundColor(.appGray.opacity(0.75))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
