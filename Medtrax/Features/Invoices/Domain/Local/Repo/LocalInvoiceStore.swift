//
//  LocalInvoiceStore.swift
//  Medtrax
//
//  Created by Hammad on 04/03/2026.
//

import Foundation

protocol LocalInvoiceStore {
    func fetchAll() async throws -> [Invoice]
    func fetch(id: UUID) async throws -> Invoice?
    func fetch(clientId: UUID) async throws -> [Invoice]
    func fetchUnsaved() async throws -> [Invoice]
    func delete(id: UUID) async throws
    func upsert(invoice: Invoice) async throws
    func deleteAll() async throws
}
