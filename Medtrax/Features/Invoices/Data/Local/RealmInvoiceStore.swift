//
//  RealmInvoiceStore.swift
//  Medtrax
//
//  Created by Codex on 09/08/2025.
//

import Foundation
import RealmSwift

final class RealmInvoiceStore: LocalInvoiceStore {

    private let configuration: Realm.Configuration

    init(configuration: Realm.Configuration) {
        self.configuration = configuration
    }

    func fetchAll() async throws -> [Invoice] {
        let realm = try makeRealm()
        let objects = realm.objects(RealmInvoiceObject.self)
            .sorted(byKeyPath: "issueDate", ascending: false)
        return decode(objects)
    }

    func fetch(id: UUID) async throws -> Invoice? {
        let realm = try makeRealm()
        guard let object = realm.object(ofType: RealmInvoiceObject.self, forPrimaryKey: id) else {
            return nil
        }
        return object.toDomain()
    }

    func fetch(clientId: UUID) async throws -> [Invoice] {
        let realm = try makeRealm()
        let objects = realm.objects(RealmInvoiceObject.self)
            .filter("clientId == %@ OR subClientId == %@", clientId, clientId)
            .sorted(byKeyPath: "issueDate", ascending: false)
        return decode(objects)
    }

    func fetchUnsaved() async throws -> [Invoice] {
        let realm = try makeRealm()
        let objects = realm.objects(RealmInvoiceObject.self)
            .filter("isSynced == false")
            .sorted(byKeyPath: "issueDate", ascending: false)
        return decode(objects)
    }

    func delete(id: UUID) async throws {
        let realm = try makeRealm()
        guard let object = realm.object(ofType: RealmInvoiceObject.self, forPrimaryKey: id) else {
            return
        }

        try await realm.asyncWrite {
            realm.delete(object)
        }
    }

    func upsert(invoice: Invoice) async throws {
        let realm = try makeRealm()
        try await realm.asyncWrite {
            if let existing = realm.object(ofType: RealmInvoiceObject.self, forPrimaryKey: invoice.id) {
                existing.update(from: invoice)
            } else {
                let object = invoice.toRealm()
                realm.add(object, update: .modified)
            }
        }
    }

    func deleteAll() async throws {
        let realm = try makeRealm()
        
        try await realm.asyncWrite {
            realm.delete(realm.objects(RealmInvoiceObject.self))
        }
    }

    private func makeRealm() throws -> Realm {
        try Realm(configuration: configuration)
    }

    private func decode(_ objects: Results<RealmInvoiceObject>) -> [Invoice] {
        objects.map({ $0.toDomain() })
    }
}
