//
//  SelectClientViewModel.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import Foundation
import Combine

@MainActor
final class SelectClientViewModel: ObservableObject {
    
    @Published private(set) var clients: [Client] = []
    @Published var errorMessage: String?
    
    
    private let clientRepo: ClientRepository
    
    init(clientRepo: ClientRepository) {
        self.clientRepo = clientRepo
    }
    
    func load() async {
        do {
            clients = try await clientRepo.fetchLocal()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
