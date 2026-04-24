//
//  Constants.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 04/03/2026.
//

import Foundation

struct Constants {
    
    static var authenticationCompleted: Bool {
        get {
            return UserDefaults.standard.bool(forKey: "authenticationCompleted")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "authenticationCompleted")
        }
    }
    static var isLaunchedBefore: Bool {
        get {
            UserDefaults.standard.bool(forKey: "isLaunchedBefore")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "isLaunchedBefore")
        }
    }
    
    static var rememberMe: Bool {
        get {
            isLaunchedBefore ? UserDefaults.standard.bool(forKey: "rememberMe") : true
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "rememberMe")
        }
    }
    
    static var onboardingCompleted: Bool {
        get {
            return UserDefaults.standard.bool(forKey: "onboardingCompleted")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "onboardingCompleted")
        }
    }
    
    static var lastInvoiceDate: Date {
        get {
            if didMigrateToRealm {
                let time = UserDefaults.standard.double(forKey: "lastInvoiceDate")
                return Date(timeIntervalSince1970: time)
            }
            return Date(timeIntervalSince1970: 0)
        }
        set {
            UserDefaults.standard.set(newValue.timeIntervalSince1970, forKey: "lastInvoiceDate")
        }
    }
    
    static var lastClientDate: Date {
        get {
            if didMigrateToRealm {
                let time = UserDefaults.standard.double(forKey: "lastClientDate")
                return Date(timeIntervalSince1970: time)
            }
            return Date(timeIntervalSince1970: 0)
        }
        set {
            UserDefaults.standard.set(newValue.timeIntervalSince1970, forKey: "lastClientDate")
        }
    }
    
    static var didMigrateToRealm: Bool {
        get {
            UserDefaults.standard.bool(forKey: "didMigrateToRealm")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "didMigrateToRealm")
        }
    }
    
    static var pending: PendingSocialSignUp? = nil
    
    static func clearAll() {
        self.onboardingCompleted = false
        self.authenticationCompleted = false
        self.lastInvoiceDate = Date(timeIntervalSince1970: 0)
        self.lastClientDate = Date(timeIntervalSince1970: 0)
    }
}
