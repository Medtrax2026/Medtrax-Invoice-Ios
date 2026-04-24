//
//  ClientFormMode.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import Foundation

enum ClientFormMode: Identifiable, Hashable {
    case create
    case edit(Client)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let client):
            return client.id.uuidString
        }
    }

    var title: String {
        switch self {
        case .create:
            return "Add New Client"
        case .edit:
            return "Edit Client"
        }
    }

    var client: Client? {
        switch self {
        case .create:
            return nil
        case .edit(let client):
            return client
        }
    }

    var showsDelete: Bool {
        switch self {
        case .create:
            return false
        case .edit:
            return true
        }
    }
}
