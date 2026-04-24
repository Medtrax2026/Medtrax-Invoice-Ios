//
//  RemoteClientStore.swift
//  Medtrax
//
//  Created by Hammad on 05/03/2026.
//

import Foundation

protocol RemoteClientStore {
    func fetchAll(uid: String) async throws -> [CloudClient]
    func fetch(after date: Date, uid: String) async throws -> [CloudClient]
    func fetch(id: UUID, uid: String) async throws -> CloudClient?
    func create(_ client: CloudClient, uid: String) async throws
    func update(_ client: CloudClient, uid: String) async throws
    func delete(id: UUID, uid: String) async throws
    func deleteAll(uid: String) async throws
}
