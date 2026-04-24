//
//  RemoteInvoiceStore.swift
//  Medtrax
//
//  Created by Hammad on 04/03/2026.
//

import Foundation

protocol RemoteInvoiceStore {
    func fetchAll(uid: String) async throws -> [CloudInvoice]
    func fetch(after date: Date, uid: String) async throws -> [CloudInvoice]
    func fetch(id: UUID, uid: String) async throws -> CloudInvoice?
    func create(_ invoice: CloudInvoice, uid: String) async throws
    func update(_ invoice: CloudInvoice, uid: String) async throws
    func updateInvoices(_ invoices: [CloudInvoice], uid: String) async throws
    func delete(id: UUID, uid: String) async throws
    func deleteAll(uid: String) async throws
}
