//
//  InvoiceRepository.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 03/03/2026.
//

import Foundation
import Combine


protocol InvoiceRepository: ConnectivityReceivable {
    
    var invoicePublisher: AnyPublisher<Void, Never> { get }
    
    func create(invoice: Invoice) async throws
    
    func update(invoice: Invoice) async throws
    
    func updateClientInfo(_ client: Client) async throws
    
    func delete(invoice: Invoice) async throws
    
    func fetchLocal() async throws -> [Invoice]
    
    func sync() async throws
    
    func eraseLocal() async throws
    
    func generateNextInvoiceNumber(for date: Date) async throws -> String
    
    func fetchLocal(id: UUID) async -> Invoice?
}
