//
//  LocalClientStore.swift
//  Medtrax
//
//  Created by Hammad on 05/03/2026.
//

import Foundation

protocol LocalClientStore {
    func fetchAll() async throws -> [Client]
    func fetch(id: UUID) async throws -> Client?
    func fetchUnsaved() async throws -> [Client]
    func delete(id: UUID) async throws
    func upsert(_ client: Client) async throws
    func deleteAll() async throws
}
