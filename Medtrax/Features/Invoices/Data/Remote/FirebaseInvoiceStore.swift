//
//  FirebaseInvoiceStore.swift
//  MedTrax
//
//  Created by Hammad Tahir on 26/02/2026.
//

import Foundation
import FirebaseFirestore

final class FirebaseInvoiceStore: RemoteInvoiceStore {

    private let db = Firestore.firestore()
    
    private func reference(uid: String) -> CollectionReference {
        db.collection("users").document(uid).collection("invoices")
    }
    
    func fetchAll(uid: String) async throws -> [CloudInvoice] {
        let snapshot = try await reference(uid: uid)
            .order(by: "issueDate", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: CloudInvoice.self)
        }
    }

    func fetch(id: UUID, uid: String) async throws -> CloudInvoice? {
        let snapshot = try await reference(uid: uid).document(id.uuidString).getDocument()
        
        guard snapshot.exists else { return nil }
        return try snapshot.data(as: CloudInvoice.self)
    }
    
    func fetch(after date: Date, uid: String) async throws -> [CloudInvoice] {
        let snapshot = try await reference(uid: uid)
            .whereField("issueDate", isGreaterThan: date)
            .getDocuments()
        let docs = snapshot.documents
        let results = docs.compactMap({ try? $0.data(as: CloudInvoice.self) })
        return results
    }

    
    func create(_ invoice: CloudInvoice, uid: String) async throws {
        let ref = reference(uid: uid).document(invoice.id.uuidString)
        let snapshot = try await ref.getDocument()

        if snapshot.exists {
            throw StoreError.recordAlreadyExists
        }
        
        let dict = try invoice.asDictionary()
        try await ref.setData(dict)
    }

    func update(_ invoice: CloudInvoice, uid: String) async throws {
        let ref = reference(uid: uid).document(invoice.id.uuidString)
        let snapshot = try await ref.getDocument()

        guard snapshot.exists else {
            throw StoreError.recordNotFound
        }

        var updatedInvoice = invoice
        updatedInvoice.updatedAt = Date()

        let dict = try updatedInvoice.asDictionary()
        try await ref.setData(dict, merge: true)
    }
    
    func updateInvoices(_ invoices: [CloudInvoice], uid: String) async throws {
        let batch = Firestore.firestore().batch()
        for invoice in invoices {
            let ref = reference(uid: uid).document(invoice.id.uuidString)
            if let fields = try? invoice.asDictionary() {
                batch.updateData(fields, forDocument: ref)
            }
        }
        try await batch.commit()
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
