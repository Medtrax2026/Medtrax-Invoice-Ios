//
//  RealmClientObject.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 19/03/2026.
//

import RealmSwift
import Foundation

final class RealmClientObject: Object {
    @Persisted(primaryKey: true) var id: UUID = UUID()
    @Persisted(indexed: true) var name: String = ""
    @Persisted var contactPerson: String?
    @Persisted var email: String?
    @Persisted var phone: String?
    @Persisted var notes: String?
    @Persisted(indexed: true) var createdAt: Date = .now
    @Persisted(indexed: true) var isSynced: Bool = false
    @Persisted var updatedAt: Date = .now
    @Persisted var invoiceIds: List<String>
    
    func update(from client: Client) {
        if client.id != self.id {
            self.id = client.id
        }
        self.name = client.name
        self.contactPerson = client.contactPerson
        self.email = client.email
        self.phone = client.phone
        self.notes = client.notes
        self.isSynced = client.isSynced
        self.createdAt = client.createdAt
        self.updatedAt = client.updatedAt
        self.invoiceIds.removeAll()
        self.invoiceIds.append(objectsIn: client.invoiceIds ?? [])
    }
    
    func toClient() -> Client {
        Client(
            id: id,
            name: name,
            contactPerson: contactPerson,
            email: email,
            phone: phone,
            notes: notes,
            isSynced: isSynced,
            createdAt: createdAt,
            updatedAt: updatedAt,
            invoiceIds: invoiceIds.isEmpty ? nil : Array(invoiceIds)
        )
    }
}
