//
//  LineItemEditorViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 13/03/2026.
//

import Combine
import Foundation

final class LineItemEditorViewModel: ObservableObject {

    @Published  var invoice: Invoice
    var mode: LineItemEditor
    
    private let invoiceRepo: InvoiceRepository
    
    @Published private(set) var isLoading = false
    @Published private(set) var didTapSave = false
    @Published private(set) var validateUpToIndex: Int? = nil
    
    
    init(invoice: Invoice, mode: LineItemEditor, invoiceRepo: InvoiceRepository) {
        self.invoice = invoice
        self.invoiceRepo = invoiceRepo
        self.mode = mode
    }
    
    private func validateRequiredFields() -> Bool {
        for lineItem in invoice.lineItems {
            guard !lineItem.description.trimmed().isEmpty else { return false }
            guard lineItem.quantity > 0 else { return false }
            guard lineItem.rate > 0 else { return false }
        }
        return true
    }
    
    func validateLineItems() -> Bool {
        if let error = Validation.validate(lineItems: invoice.lineItems) {
            AlertManager.shared.showAlert(message: error)
            return false
        }
        return true
    }
    
    func save(router: Router, dismiss: () -> Void) async {
        didTapSave = true
        validateUpToIndex = invoice.lineItems.count - 1
        guard validateRequiredFields() else { return }
        guard validateLineItems() else { return }
        
        do {
            isLoading = true
            defer { isLoading = false }
            
            switch mode {
            case .add, .edit:
                try await invoiceRepo.update(invoice: invoice)
                dismiss()
            case .createInvoice:
                router.pushInvoices(.invoiceSummaryDetails(invoice: invoice))
            }
        }
        catch {
            AlertManager.shared.showAlert(message: error)
        }
    }
}
