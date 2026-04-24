//
//  AppContainer.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 23/02/2026.
//

import Combine

@MainActor
final class AppContainer: ObservableObject {
    
    private let invoiceStore: LocalInvoiceStore
    private let clientStore: LocalClientStore
    // UI Accessible
    let invoiceRepo: InvoiceRepository
    
    let clientRepo: ClientRepository
    
    let authRepo: AuthRepository
    
    let userRepo: UserRepository
    
    private let storageManager: StorageManaging
    
    private let syncCoordinator: AppSyncCoordinator
    
    let session: SessionStore
    
    let authContext: AuthContextProviding
    private let networkContext: NetworkContextProviding
    
    init() {
        
        // Local Realm
        let realmConfiguration = RealmStoreConfiguration.makeConfiguration()
        
        self.invoiceStore = RealmInvoiceStore(configuration: realmConfiguration)
        self.clientStore = RealmClientStore(configuration: realmConfiguration)
        
        // Remote/Cloud Stores
        let remoteInvoiceStore: RemoteInvoiceStore = FirebaseInvoiceStore()
        let remoteClientStore: RemoteClientStore = FirebaseClientStore()
        
        // Firebase Repos
        let firebaseAuthRepo: FirebaseAuthRepository = FirebaseAuthRepositoryImpl()
        let firebaseUserRepo: FirebaseUserRepository = FirebaseUserRepositoryImpl()
        
        // App-Level Repos
        self.storageManager = FirebaseStorageManager()
        self.authRepo = AuthRepositoryImpl(firebaseAuthRepo: firebaseAuthRepo)
        
        // Services
        let networkService = NetworkService()
        
        
        // Repositories (Implementations)
        self.userRepo = UserRepositoryImpl(
            firebaseUserRepo: firebaseUserRepo,
            authRepo: authRepo,
            storage: storageManager,
            invoiceStore: remoteInvoiceStore,
            clientStore: remoteClientStore
        )
        
        self.invoiceRepo = InvoiceRepositoryImpl(
            localStore: invoiceStore,
            remoteStore: remoteInvoiceStore,
            userSession: authRepo
        )
        
        self.clientRepo = ClientRepositoryImpl(
            localStore: clientStore,
            remoteStore: remoteClientStore,
            userSession: authRepo
        )
        
        let migration = InvoiceMigrationFirebase(clientRepo: clientRepo, invoiceRepo: invoiceRepo)
        migration.performMigration()
        
        // Contexts
        self.networkContext = NetworkContextAdapter(service: networkService)
        self.authContext = AuthContextAdapter(service: authRepo)
        
        // Sync Coordinator
        self.syncCoordinator = AppSyncCoordinator(
            networkContext: networkContext,
            authContext: authContext,
            invoiceRepo: invoiceRepo,
            clientRepo: clientRepo,
            userRepo: userRepo
        )
        self.session = SessionStore(userRepo: userRepo)
    }
    
    func start() {
        self.session.start()
        self.syncCoordinator.startTimer()
    }
    
    func stop() {
        self.session.stop()
        self.syncCoordinator.stopTimer()
    }
}
