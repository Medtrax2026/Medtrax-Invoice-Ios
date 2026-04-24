//
//  InvoiceDetailViewModel.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 13/03/2026.
//

import Combine
import Foundation

class InvoiceDetailViewModel: ObservableObject {
    
    private let invoiceRepo: InvoiceRepository
    
    @Published var invoice: Invoice
    @Published private(set) var userModel: UserModel? = nil
    
    private var bag = Set<AnyCancellable>()
    
    init(invoice: Invoice, invoiceRepo: InvoiceRepository, session: SessionStore) {
        self.invoiceRepo = invoiceRepo
        self.invoice = invoice
        
        self.userModel = session.user
        session.$user
            .receive(on: RunLoop.main)
            .sink { [weak self] user in
                self?.userModel = user
            }
            .store(in: &bag)
        
        invoiceRepo.invoicePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] in
                Task {
                    if let invoice = await invoiceRepo.fetchLocal(id: invoice.id) {
                        self?.invoice = invoice
                    }
                }
            }
            .store(in: &bag)
    }
}
