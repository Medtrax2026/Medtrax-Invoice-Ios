//
//  InvoiceMigrationFirebase.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 16/03/2026.
//


class InvoiceMigrationFirebase {
    
    let clientRepo: ClientRepository
    let invoiceRepo: InvoiceRepository
    
    init(clientRepo: ClientRepository, invoiceRepo: InvoiceRepository) {
        self.clientRepo = clientRepo
        self.invoiceRepo = invoiceRepo
    }
    
    func performMigration() {
        Task {
            guard let clients = try? await clientRepo.fetchLocal() else { return }
            guard let invoices = try? await invoiceRepo.fetchLocal() else { return }
            
            for invoice in invoices {
                var invoice = invoice
                if invoice.subClient == nil, let clientId = invoice.clientId, let client = clients.first(where: { $0.id == clientId }) {
                    invoice.subClient = client.toSubClient()
                    Task { try await invoiceRepo.update(invoice: invoice) }
                }
            }
        }
    }
}
