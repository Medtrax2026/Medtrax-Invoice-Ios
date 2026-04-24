//
//  FirebaseClientStore.swift
//  MedTrax
//
//  Created by Hammad Tahir on 26/02/2026.
//

import Foundation
import FirebaseFirestore

final class FirebaseClientStore: RemoteClientStore {
    
    private let db = Firestore.firestore()
    private func reference(uid: String) -> CollectionReference {
        db.collection("users").document(uid).collection("clients")
    }
    
    func fetchAll(uid: String) async throws -> [CloudClient] {
        let snapshot = try await reference(uid: uid)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: CloudClient.self)
        }
    }
    
    func fetch(id: UUID, uid: String) async throws -> CloudClient? {
        let snapshot = try await reference(uid: uid).document(id.uuidString).getDocument()

        guard snapshot.exists else { return nil }
        return try snapshot.data(as: CloudClient.self)
    }
    
    func fetch(after date: Date, uid: String) async throws -> [CloudClient] {
        let safeDate = max(date, Date(timeIntervalSince1970: 0))
    
        let snapshot = try await reference(uid: uid)
            .whereField("updatedAt", isGreaterThan: safeDate)
            .getDocuments()

        let results = snapshot.documents.compactMap {
            try? $0.data(as: CloudClient.self)
        }
        return results
    }
    
    func create(_ client: CloudClient, uid: String) async throws {
        let ref = reference(uid: uid).document(client.id.uuidString)
        let snapshot = try await ref.getDocument()
        
        if snapshot.exists {
            throw StoreError.recordAlreadyExists
        }
        
        let dict = try client.asDictionary()
        
        return try await ref.setData(dict)
    }
    
    func update(_ client: CloudClient, uid: String) async throws {
        let ref = reference(uid: uid).document(client.id.uuidString)
        let snapshot = try await ref.getDocument()
        
        guard snapshot.exists else {
            throw StoreError.recordNotFound
        }
        
        var updatedClient = client
        updatedClient.updatedAt = Date()
        
        let dict = try updatedClient.asDictionary()
        try await ref.setData(dict, merge: true)
    }
    
    func delete(id: UUID, uid: String) async throws {
        try await reference(uid: uid).document(id.uuidString).delete()
    }
    
    func deleteAll(uid: String) async throws {
        try await deleteAllDocuments(in: reference(uid: uid))
    }

    private func deleteAllDocuments(in collection: CollectionReference, batchSize: Int = 200) async throws {
        while true {
            let snapshot = try await collection
                .limit(to: batchSize)
                .getDocuments()

            if snapshot.documents.isEmpty { break }

            let batch = db.batch()
            snapshot.documents.forEach { batch.deleteDocument($0.reference) }
            try await batch.commit()
        }
    }
}
