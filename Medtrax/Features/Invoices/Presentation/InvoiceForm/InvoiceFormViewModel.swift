//
//  InvoiceFormViewModel.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

import Foundation
import Combine

@MainActor
final class InvoiceFormViewModel: ObservableObject, Hashable, Equatable {
    
    static func == (lhs: InvoiceFormViewModel, rhs: InvoiceFormViewModel) -> Bool {
        lhs.invoice.id == rhs.invoice.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(invoice.id)
    }
  

    @Published var errorMessage: String? = nil
    
    private let invoiceRepo: InvoiceRepository
    
    @Published var isGeneratingInvoiceNumber = false
    
    @Published var isLoading = false

    @Published var invoice: Invoice
    
    /// Add Line Items
    @Published var lineItemsConflictMessage: String? = nil
    
    let mode: InvoiceEditorMode

    init(invoiceRepo: InvoiceRepository, mode: InvoiceEditorMode) {
        self.invoiceRepo = invoiceRepo
        self.mode = mode
        switch mode {
        case .create(let client):
            self.invoice = Invoice(clientId: client.id, subClient: client.toSubClient())
        case .fullEdit(let invoice), .quickEdit(let invoice):
            self.invoice = invoice
        }
        if self.invoice.lineItems.isEmpty {
            self.invoice.lineItems = [InvoiceLineItem()]
        }
    }
    
    func validateDate() throws {

        if invoice.dueDate < invoice.issueDate {
            throw FormError("Due date cannot be earlier than issue date.")
        }
    }
    
    func save(isDraft: Bool) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try validateDate()
            
            invoice.subtotal = invoice.subtotalValue
            invoice.isDraft = isDraft
            
            switch mode {
            case .create:
                try await invoiceRepo.create(invoice: invoice)
            case .quickEdit, .fullEdit:
                try await invoiceRepo.update(invoice: invoice)
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func validateLineItems() -> Bool {
        if let error = Validation.validate(lineItems: invoice.lineItems) {
            lineItemsConflictMessage = error
            return false
        }
        lineItemsConflictMessage = nil
        return true
    }
    
    
    // MARK: Add Line Items
    
    func loadInvoiceNumberIfNeeded() async {
        guard case .create = mode else { return }
        guard invoice.invoiceNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        isGeneratingInvoiceNumber = true
        defer { isGeneratingInvoiceNumber = false }

        do {
            let invoiceNumber = try await invoiceRepo.generateNextInvoiceNumber(for: invoice.issueDate)
            invoice.invoiceNumber = invoiceNumber
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func refreshInvoiceNumberForIssueDateChange() async {
        guard case .create = mode else { return }
        do {
            let newNumber = try await invoiceRepo.generateNextInvoiceNumber(for: invoice.issueDate)
            invoice.invoiceNumber = newNumber
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
