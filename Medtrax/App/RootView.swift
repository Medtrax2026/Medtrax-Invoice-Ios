//
//  RootView.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

import SwiftUI
import Combine

final class RootViewModel: ObservableObject {
    
    @Published private(set) var isLoggedIn = false
    
    var cancellable: AnyCancellable? = nil
    
    init(auth: AuthContextProviding) {
        self.isLoggedIn = false
        self.cancellable = auth.isLoggedInPublisher
            .receive(on: RunLoop.main)
            .sink { isLoggedIn in
                self.isLoggedIn = isLoggedIn
            }
    }
}

struct RootView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    @StateObject var vm: RootViewModel
    @StateObject private var router = Router()
    
    @AppStorage("splashScreenCompleted") private var splashScreenCompleted = false
    @AppStorage("onboardingCompleted") private var onboardingCompleted = false
    @AppStorage("authenticationCompleted") private var authenticationCompleted: Bool = false
    
    var body: some View {
        
        ZStack {
            if splashScreenCompleted {
                if vm.isLoggedIn && authenticationCompleted {
                    if onboardingCompleted {
                        Tabbar()
                            .onAppear {
                                container.start()
                                router.popToRootCreateInvoice()
                                router.popToRootSettings()
                            }
                            .onDisappear {
                                container.stop()
                                router.selectedIndex = 0
                            }
                    }
                    else {
                        BusinessInformationView()
                    }
                }
                else {
                    LoginView()
                }
            }
            else {
                SplashScreen()
            }
        }
        .environmentObject(router)
    }
}
