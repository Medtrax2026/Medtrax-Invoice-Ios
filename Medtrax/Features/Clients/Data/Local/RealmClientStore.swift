//
//  RealmClientStore.swift
//  Medtrax
//
//  Created by Codex on 09/08/2025.
//

import Foundation
import RealmSwift

final class RealmClientStore: LocalClientStore {

    private let configuration: Realm.Configuration

    init(configuration: Realm.Configuration) {
        self.configuration = configuration
    }

    func fetchAll() async throws -> [Client] {
        let realm = try makeRealm()
        let objects = realm.objects(RealmClientObject.self)
            .sorted(byKeyPath: "name", ascending: true)
        return decode(objects)
    }

    func fetch(id: UUID) async throws -> Client? {
        let realm = try makeRealm()
        guard let object = realm.object(ofType: RealmClientObject.self, forPrimaryKey: id) else {
            return nil
        }
        return object.toClient()
    }

    func fetchUnsaved() async throws -> [Client] {
        let realm = try makeRealm()
        let objects = realm.objects(RealmClientObject.self)
            .filter("isSynced == false")
            .sorted(byKeyPath: "createdAt", ascending: false)
        return decode(objects)
    }

    func delete(id: UUID) async throws {
        let realm = try makeRealm()
        guard let object = realm.object(ofType: RealmClientObject.self, forPrimaryKey: id) else {
            return
        }

        try await realm.asyncWrite {
            realm.delete(object)
        }
    }

    func upsert(_ client: Client) async throws {
        let realm = try makeRealm()
        
        try await realm.asyncWrite {
            if let existing = realm.object(ofType: RealmClientObject.self, forPrimaryKey: client.id) {
                existing.update(from: client)
            } else {
                let object = client.toRealm()
                realm.add(object, update: .modified)
            }
        }
    }

    func deleteAll() async throws {
        let realm = try makeRealm()

        try await realm.asyncWrite {
            realm.delete(realm.objects(RealmClientObject.self))
        }
    }

    private func makeRealm() throws -> Realm {
        try Realm(configuration: configuration)
    }

    private func decode(_ objects: Results<RealmClientObject>) -> [Client] {
        return objects.map({ $0.toClient() })
    }
}
