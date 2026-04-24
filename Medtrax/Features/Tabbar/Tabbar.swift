//
//  Tabbar.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

import SwiftUI


struct Tabbar: View {
    
    @EnvironmentObject private var container: AppContainer
    
    @EnvironmentObject private var router: Router
    
    @StateObject private var alertManager = AlertManager.shared
    
    private var showTabBar: Bool {
        !router.isTabBarHidden && router.clientPath.isEmpty && router.invoicePath.isEmpty && router.settingsPath.isEmpty && router.createInvoicePath.isEmpty
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            let factory = RouteViewFactory(container: container)
            TabView(selection: $router.selectedIndex) {
                NavigationStack(path: $router.invoicePath) {
                    InvoiceListView(invoiceRepo: container.invoiceRepo, clientRepo: container.clientRepo)
                        .navigationDestination(for: InvoiceRoute.self) { route in
                            factory.makeInvoiceFactory(route)
                        }
                }
                .toolbar(.hidden, for: .tabBar)
                .tag(0)
                
                NavigationStack(path: $router.createInvoicePath) {
                    SelectClientView(clientRepo: container.clientRepo)
                        .navigationDestination(for: InvoiceRoute.self) { route in
                            factory.makeInvoiceFactory(route)
                        }
                }
                .toolbar(.hidden, for: .tabBar)
                .tag(1)
                
                NavigationStack(path: $router.clientPath) {
                    ClientsView(clientRepo: container.clientRepo, showBackButton: false)
                }
                .toolbar(.hidden, for: .tabBar)
                .tag(2)
                
                NavigationStack(path: $router.settingsPath) {
                    SettingsView()
                        .navigationDestination(for: SettingsRoute.self) { route in
                            factory.makeSettingsRoute(route)
                        }
                }
                .toolbar(.hidden, for: .tabBar)
                .tag(3)
            }
            if showTabBar {
                CustomTabBar(selectedTab: $router.selectedIndex)
            }
        }
        .ignoresSafeArea(edges: [.bottom, .horizontal])
        .environmentObject(router)
        .alert("Alert", isPresented: $alertManager.isPresented) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertManager.message)
                .multilineTextAlignment(.center)
        }
    }
}
