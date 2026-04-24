//
//  SwiftDataClientStore.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//
/*
import Foundation
import SwiftData

final actor SwiftDataClientStore: LocalClientStore {
    
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() async throws -> [Client] {
        let descriptor = FetchDescriptor<ClientRecord>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        let records = try context.fetch(descriptor)
        return records.map { $0.toDomain() }
    }
    
    func fetchUnsaved() async throws -> [Client] {
        let descriptor = FetchDescriptor<ClientRecord>(
            predicate: #Predicate { $0.isSynced == false },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let records = try context.fetch(descriptor)
        return records.map { $0.toDomain() }
    }
    
    func fetch(id: UUID) async throws -> Client? {
        return try? findClientRecord(id: id)?.toDomain()
    }
    
    func upsert(_ client: Client) async throws {
        if let record = try findClientRecord(id: client.id) {
            record.update(from: client)
            context.insert(record)
        } else {
            let record = await client.toRecord()
            context.insert(record)
        }
            
        try context.save()
    }
    
    func deleteAll() async throws {
        try context.delete(model: ClientRecord.self)
    }

    func delete(id: UUID) async throws {
        if let record = try findClientRecord(id: id) {
            context.delete(record)
            try context.save()
        }
    }

    private func findClientRecord(id: UUID) throws -> ClientRecord? {
        let predicate = #Predicate<ClientRecord> { $0.id == id }
        var descriptor = FetchDescriptor<ClientRecord>(predicate: predicate)
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}

*/
