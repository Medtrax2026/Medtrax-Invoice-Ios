//
//  InvoiceListViewModel.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//


import Foundation
import Combine
//import SwiftUI

@MainActor
final class InvoiceListViewModel: ObservableObject {

    @Published private(set) var invoices: [Invoice] = []
    @Published private(set) var paidInvoices: [Invoice] = []
    @Published private(set) var overDueInvoices: [Invoice] = []
    @Published private(set) var clients: [Client] = []
    @Published var errorMessage: String?
    @Published private(set) var updatingInvoiceId: UUID? = nil
    
    private let invoiceRepo: InvoiceRepository
    private let clientRepo: ClientRepository
    private var bag = Set<AnyCancellable>()

    init(invoiceRepo: InvoiceRepository, clientRepo: ClientRepository) {
        self.invoiceRepo = invoiceRepo
        self.clientRepo = clientRepo
        
        self.fetchInvoices()
        invoiceRepo.invoicePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                self?.fetchInvoices()
            }
            .store(in: &bag)
    }
    
    private func fetchInvoices() {
        Task {
            let invoices = try await invoiceRepo.fetchLocal()
            await MainActor.run {
                self.invoices = invoices
                self.paidInvoices = invoices.filter({ $0.isPaid })
                self.overDueInvoices = invoices.filter({ $0.overDue })
            }
        }
    }
    
    func refreshData() async {
        do {
            self.clients = try await clientRepo.fetchLocal()
        }
        catch {
            print("Error Fetching Invoices: \(error)")
        }
    }
    
    func changeStatus(invoice: Invoice, isPaid: Bool) {
        var invoice = invoice
        invoice.isPaid = isPaid
        updatingInvoiceId = invoice.id
        Task {
            do {
                try await invoiceRepo.update(invoice: invoice)
            }
            catch {
                print("Invoice Failed to update")
            }
            await MainActor.run {
//                withAnimation {
                    updatingInvoiceId = nil
                    if isPaid {
                        overDueInvoices.removeAll(where: { $0.id == invoice.id })
                        paidInvoices.append(invoice)
                    }
                    else {
                        paidInvoices.removeAll(where: { $0.id == invoice.id })
                        overDueInvoices.append(invoice)
                    }
                    if let index = invoices.firstIndex(where: { $0.id == invoice.id }) {
                        invoices[index] = invoice
                    }
//                }
            }
        }
    }
    
    func delete(invoice: Invoice) async {
        do {
            try await invoiceRepo.delete(invoice: invoice)
        }
        catch {
            errorMessage = error.localizedDescription
        }
    }
}
