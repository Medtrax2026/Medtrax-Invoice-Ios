//
//  MedTraxApp.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import SwiftUI
import CoreData
import FirebaseCore

//class AppDelegate: NSObject, UIApplicationDelegate {
//    func application(_ application: UIApplication,
//                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
//        FirebaseApp.configure()
//        return true
//    }
//}

@main
struct MedTraxApp: App {

    @StateObject private var container: AppContainer

    init() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        let container = AppContainer()
        if !Constants.rememberMe {
            try? container.authRepo.signOut()
            Constants.onboardingCompleted = false
            Constants.authenticationCompleted = false
        }
        if !Constants.isLaunchedBefore {
            Constants.rememberMe = true
            Constants.isLaunchedBefore = true
        }
        _container = StateObject(wrappedValue: container)
    }

    var body: some Scene {
        WindowGroup {
            RootView(vm: RootViewModel(auth: container.authContext))
                .environmentObject(container)
        }
    }
}
