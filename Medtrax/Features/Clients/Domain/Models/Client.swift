//
//  Client.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import Foundation

struct Client: Identifiable, Equatable, Hashable , Codable{
    let id: UUID
    var name: String
    var contactPerson: String?
    var email: String?
    var phone: String?
    var notes: String?
    var isSynced: Bool
    var createdAt: Date
    var updatedAt: Date
    var invoiceIds: [String]?
    
    func toRealm() -> RealmClientObject {
        let object = RealmClientObject()
        object.update(from: self)
        return object
    }
    
    func toCloud() -> CloudClient {
        CloudClient(
            id: id,
            name: name,
            contactPerson: contactPerson,
            email: email,
            phone: phone,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            invoiceIds: invoiceIds
        )
    }
    
    func toSubClient() -> SubClient {
        SubClient(
            id: id,
            name: name,
            contactPerson: contactPerson,
            email: email,
            phone: phone,
            notes: notes
        )
    }
}
