//
//  ClientRepositoryImpl.swift
//  Medtrax
//
//  Created by Hammad on 05/03/2026.
//

import Foundation

final class ClientRepositoryImpl: ClientRepository {
    
    private let localStore: LocalClientStore
    private let remoteStore: RemoteClientStore
    private let userSession: UserSessionProviding
    private var isSyncingLocal = false
    private var isSyncingCloud = false
    
    init(localStore: LocalClientStore, remoteStore: RemoteClientStore, userSession: UserSessionProviding) {
        self.localStore = localStore
        self.remoteStore = remoteStore
        self.userSession = userSession
    }
    
    func create(client: Client) async throws {
        guard let uid = userSession.uid else { return }
        try await localStore.upsert(client)
        try await remoteStore.create(client.toCloud(), uid: uid)
    }
    
    func update(client: Client) async throws {
        guard let uid = userSession.uid else { return }
        try await localStore.upsert(client)
        try await remoteStore.update(client.toCloud(), uid: uid)
    }
    
    func delete(client: Client) async throws {
        guard let uid = userSession.uid else { return }
        try await remoteStore.delete(id: client.id, uid: uid)
        try await localStore.delete(id: client.id)
    }
    
    func fetchLocal() async throws -> [Client] {
        try await localStore.fetchAll()
    }
    
    func fetchRemote() async throws -> [Client] {
        try await syncCloud()
        let clients = try await localStore.fetchAll()
        return clients
    }
    
    func fetchLocal(id: UUID) async throws -> Client? {
        try await localStore.fetch(id: id)
    }
    
    func sync() async throws {
        try await syncCloud()
        try await syncLocal()
    }
    
    func eraseLocal() async throws {
        try await localStore.deleteAll()
    }
    
    private func syncLocal() async throws {
        guard isSyncingLocal == false else { return }
        isSyncingLocal = true
        defer { Task { isSyncingLocal = false } }
        let unsavedClients = try await localStore.fetchUnsaved()
        
        await withTaskGroup(of: Void.self) { taskGroup in
            for client in unsavedClients {
                taskGroup.addTask {
                    var client = client
                    do {
                        try await self.create(client: client)
                        client.isSynced = true
                        try await self.updateLocally(client: client)
                    } catch {
                        print("Client sync failed: \(error.localizedDescription)")
                    }
                }
            }
            
            await taskGroup.waitForAll()
        }
    }
    
    private func syncCloud() async throws {
        guard isSyncingCloud == false else { return }
        isSyncingCloud = true
        defer { Task { isSyncingCloud = false } }
        guard let uid = userSession.uid else { throw FormError("No user id found") }
        
        let date = Constants.lastClientDate
        let latestClients = try await remoteStore.fetch(after: date, uid: uid)
        let clients = latestClients.map({ $0.toDomain() })
        for client in clients {
            do {
                try await updateLocally(client: client)
            }
            catch {
                print("Failed to cache client from cloud: \(error)")
            }
        }
        
        if let latestDate = latestClients.map({ $0.updatedAt }).max() {
            Constants.lastClientDate = latestDate
        }
    }
    
    private func updateLocally(client: Client) async throws {
        try await localStore.upsert(client)
    }
    
    func setConnected(_ on: Bool) async {
        if on {
            do {
                try await sync()
            }
            catch {
                print("Failed to sync clients: \(error)")
            }
        }
    }
}
