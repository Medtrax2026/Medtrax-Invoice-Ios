//
//  InvoiceSummaryDetailViewModel.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 14/03/2026.
//

import Combine

class InvoiceSummaryDetailViewModel: ObservableObject {
    
    let invoice: Invoice
    let invoiceRepo: InvoiceRepository
    
    @Published private(set) var isLoading = false
    
    init(invoice: Invoice, invoiceRepo: InvoiceRepository) {
        self.invoice = invoice
        self.invoiceRepo = invoiceRepo
    }
    
    @MainActor
    func save(isDraft: Bool) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            var invoice = invoice
            invoice.isDraft = isDraft
            try await invoiceRepo.create(invoice: invoice)
            return true
        }
        catch {
            AlertManager.shared.showAlert(message: error)
            return false
        }
    }
}
