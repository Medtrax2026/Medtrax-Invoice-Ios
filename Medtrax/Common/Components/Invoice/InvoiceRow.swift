//
//  InvoiceRow.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 17/03/2026.
//

import SwiftUI

struct InvoiceRow: View {
    let invoice: Invoice
    let client: Client?
    let isLoading: Bool
    
    var statusChanged: (_ isPaid: Bool) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(client?.name ?? invoice.subClient?.name ?? "")
                        .font(.sfRounded(size: 16, weight: .semibold))
                        .foregroundStyle(Color.appBlack)
                    
                    Text(invoice.invoiceNumber)
                        .font(.sfRounded(size: 14, weight: .regular))
                        .foregroundStyle(Color.textGray)
                }
                
                Spacer()
                
//                if invoice.isPaid || invoice.overDue {
                    
                    if isLoading {
                        ProgressView()
                    }
                    else {
                        Menu {
                            Button("Paid") {
                                statusChanged(true)
                            }
                            Button("Unpaid") {
                                statusChanged(false)
                            }
                        } label: {
                            Text(invoice.isPaid ? "Paid" : "Unpaid")
                                .font(.sfRounded(size: 12, weight: .medium))
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background {
                                    RoundedRectangle(cornerRadius: 50)
                                        .fill(
                                            invoice.isPaid ? Color.appGreen : invoice.overDue ? Color.appRed : Color.appGray
                                        )
                                }
                        }
                    }
//                }
            }
            
            HStack {
                Text(invoice.dueDate.formatted())
                    .font(.sfRounded(size: 14, weight: .regular))
                    .foregroundStyle(Color.textGray)
                
                Spacer()
                
                Text("$\(invoice.subtotalValue, specifier: "%.2f")")
                    .font(.sfRounded(size: 16, weight: .semibold))
                    .foregroundStyle(Color.appBlack)
            }
            
            Divider()
        }
        .padding(.vertical, 20)
        .frame(height: 116)
    }
}
