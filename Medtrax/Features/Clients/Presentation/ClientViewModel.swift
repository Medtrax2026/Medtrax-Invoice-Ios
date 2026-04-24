//
//  ClientViewModel.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import Foundation
import Combine

@MainActor
final class ClientViewModel: ObservableObject {
    
    @Published private(set) var clients: [Client] = []
    @Published var errorMessage: String?
    
    let clientRepo: ClientRepository
    
    init(clientRepo: ClientRepository) {
        self.clientRepo = clientRepo
    }
    
    func load(fromCloud: Bool) async {
        do {
            if fromCloud {
                clients = try await clientRepo.fetchRemote()
            }
            else {
                clients = try await clientRepo.fetchLocal()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func delete(_ client: Client) async -> Bool {
        do {
            try await clientRepo.delete(client: client)
            await load(fromCloud: false)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
