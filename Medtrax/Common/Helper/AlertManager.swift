//
//  AlertManager.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 03/03/2026.
//


import Foundation
import Combine

final class AlertManager: ObservableObject {
    
    static let shared = AlertManager() // Singleton instance
    
    @Published var message: String = ""
    
    @Published var isPresented: Bool = false
    
    private init() {}
    
    func showAlert(message: String) {
        DispatchQueue.main.async {
            self.message = message
            self.isPresented = true
        }
    }
    
    func showAlert(message: Error) {
        DispatchQueue.main.async {
            self.message = message.localizedDescription
            self.isPresented = true
        }
    }
}
