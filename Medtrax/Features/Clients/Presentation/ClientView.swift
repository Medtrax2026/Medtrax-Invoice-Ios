//
//  ClientsView.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import SwiftUI

struct ClientsView: View {
    @EnvironmentObject private var router: Router
    @StateObject private var viewModel: ClientViewModel
    @State private var formMode: ClientFormMode?
    @State private var clientPendingDelete: Client?
    @State private var showDeletePopup = false
    
    let showBackButton: Bool
    
    init(clientRepo: ClientRepository, showBackButton: Bool) {
        _viewModel = StateObject(
            wrappedValue: ClientViewModel(clientRepo: clientRepo)
        )
        self.showBackButton = showBackButton
    }
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                if showBackButton {
                    BackButtonTitle(title: "Clients")
                        .padding(.bottom, 30)
                        .padding(.horizontal, 30)
                }
                else {
                    Text("Clients")
                        .font(.sfRounded(size: 30, weight: .semibold))
                        .foregroundColor(.appBlack)
                        .padding(.top, 18)
                        .padding(.bottom, 22)
                }
                
                if viewModel.clients.isEmpty {
                    VStack(spacing: 14) {
                        Image(.clientEmpty)
                            .resizable()
                            .frame(width: 220, height: 182)
                        
                        HStack(spacing: 0) {
                            Text("No Clients ")
                                .font(.sfRounded(size: 30, weight: .semibold))
                                .foregroundColor(.appBlack)
                            
                            Text("Yet")
                                .font(.sfRounded(size: 30, weight: .semibold))
                                .foregroundColor(.appBlue)
                        }
                        .padding(.top, 18)
                        
                        Text("Add first client to begin invoicing")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.appGray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(Array(viewModel.clients.enumerated()), id: \.element.id) { index, client in
                                ClientRow(
                                    client: client,
                                    isFirst: index == 0,
                                    isLast: index == viewModel.clients.count - 1,
                                    isSelected: false,
                                    isPreviousRowSelected: false
                                ) {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        formMode = .edit(client)
                                        router.isTabBarHidden = true
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 120)
                    }
                    .refreshable {
                        await viewModel.load(fromCloud: true)
                    }
                }
            }
            
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    BlueCircleButton(image: .whiteplus) {
                        withAnimation(.easeOut(duration: 0.3)) {
                            formMode = .create
                            router.isTabBarHidden = true
                        }
                    }
                    .padding(.trailing, 26)
                    .padding(.bottom, 80)
                }
            }
                    
                    ClientSheetView(
                        isPresented: formMode != nil,
                        mode: formMode ?? .create,
                        onClose: {
                            withAnimation(.easeOut(duration: 0.3)) {
                                formMode = nil
                                router.isTabBarHidden = false
                            }
                        },
                        onDeleteTap: { client in
                            clientPendingDelete = client
                            withAnimation(.easeOut(duration: 0.3)) {
                                showDeletePopup = true
                            }
                        },
                        onSaved: {
                            Task {
                                await viewModel.load(fromCloud: false)
                            }
                            withAnimation(.easeOut(duration: 0.3)) {
                                formMode = nil
                                router.isTabBarHidden = false
                            }
                        }
                    )
            
            if showDeletePopup, let clientPendingDelete {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showDeletePopup = false
                            self.clientPendingDelete = nil
                        }
                    }
                    .zIndex(3)
                
                RedPopUp(
                    image: .bin,
                    title: "Delete Client",
                    subtitle: "Are you sure you want to delete client?\nThis action cannot be undone.",
                    buttonText: "Yes, delete",
                    onCancel: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showDeletePopup = false
                            self.clientPendingDelete = nil
                            router.isTabBarHidden = false
                        }
                    },
                    action: {
                        Task {
                            let didDelete = await viewModel.delete(clientPendingDelete)
                            
                            if didDelete {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    showDeletePopup = false
                                    formMode = nil
                                    self.clientPendingDelete = nil
                                    router.isTabBarHidden = false
                                }
                            }
                        }
                    }
                )
                .zIndex(4)
                .transition(.scale(scale: 0.96).combined(with: .opacity))
            }
        }
        .navigationBarBackButtonHidden()
        .task {
            await viewModel.load(fromCloud: false)
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
