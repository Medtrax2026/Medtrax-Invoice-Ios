//
//  ClientRepository.swift
//  Medtrax
//
//  Created by Hammad on 05/03/2026.
//

import Foundation

protocol ClientRepository: ConnectivityReceivable {
    
    func create(client: Client) async throws
    
    func update(client: Client) async throws
    
    func delete(client: Client) async throws
    
    func fetchLocal() async throws -> [Client]
    
    func fetchLocal(id: UUID) async throws -> Client?
    
    func sync() async throws
    
    func fetchRemote() async throws -> [Client]
    
    func eraseLocal() async throws
}
