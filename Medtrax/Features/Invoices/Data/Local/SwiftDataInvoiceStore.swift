//
//  SwiftDataInvoiceStore.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//
/*
import Foundation
import SwiftData

final actor SwiftDataInvoiceStore: LocalInvoiceStore {
    
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() async throws -> [Invoice] {
        let descriptor = FetchDescriptor<InvoiceRecord>(
            sortBy: [SortDescriptor(\.issueDate, order: .reverse)]
        )
        let records = try context.fetch(descriptor)
        return records.map { $0.toDomain() }
    }
    
    func fetchUnsaved() async throws -> [Invoice] {
        let descriptor = FetchDescriptor<InvoiceRecord>(
            predicate: #Predicate { $0.isSynced == false },
            sortBy: [SortDescriptor(\.issueDate, order: .reverse)]
        )
        let records = try context.fetch(descriptor)
        return records.map({ $0.toDomain() })
    }
    
    func fetch(clientId: UUID) async throws -> [Invoice] {
        let descriptor = FetchDescriptor<InvoiceRecord>(
            predicate: #Predicate { $0.clientId == clientId || $0.subClientId == clientId },
            sortBy: [SortDescriptor(\.issueDate, order: .reverse)]
        )
        let records = try context.fetch(descriptor)
        return records.map({ $0.toDomain() })
    }
    
    func fetch(id: UUID) async throws -> Invoice? {
        return try? findInvoiceRecord(id: id)?.toDomain()
    }

    func delete(id: UUID) async throws {
        if let record = try findInvoiceRecord(id: id) {
            context.delete(record)
            try context.save()
        }
    }
    
    func deleteAll() async throws {
        try context.delete(model: InvoiceRecord.self)
    }
    
    func upsert(invoice: Invoice) async throws {
        // update
        if let record = try findInvoiceRecord(id: invoice.id) {
            record.update(from: invoice)
        }
        // create
        else {
            let record = await invoice.toRecord()
            context.insert(record)
        }
        try context.save()
    }
    
    private func findInvoiceRecord(id: UUID) throws -> InvoiceRecord? {
        let predicate = #Predicate<InvoiceRecord> { $0.id == id }
        var descriptor = FetchDescriptor<InvoiceRecord>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func findClientRecord(id: UUID) throws -> ClientRecord? {
        let predicate = #Predicate<ClientRecord> { $0.id == id }
        var descriptor = FetchDescriptor<ClientRecord>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
*/
