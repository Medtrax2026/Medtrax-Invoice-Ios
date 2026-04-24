//
//  SelectClientView.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import SwiftUI

struct SelectClientView: View {
    
    private let clientRepo: ClientRepository
    
    @StateObject private var viewModel: SelectClientViewModel
    
    @State private var selectedClientId: UUID?
    @State private var formMode: ClientFormMode?
    
    @EnvironmentObject private var router: Router
    
    init(clientRepo: ClientRepository) {
        self.clientRepo = clientRepo
        _viewModel = StateObject(wrappedValue: SelectClientViewModel(clientRepo: clientRepo))
    }
    
    private var selectedClient: Client? {
        guard let selectedClientId else { return nil }
        return viewModel.clients.first(where: { $0.id == selectedClientId })
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                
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
                        
                        Button {
                            withAnimation(.easeOut(duration: 0.3)) {
                                formMode = .create
                                router.isTabBarHidden = true
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.appBlue)
                                
                                Text("Add New Client")
                                    .font(.sfRounded(size: 14, weight: .medium))
                                    .foregroundColor(.appBlue)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(Color.lightGray.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                }
                else {
                    ZStack {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 0) {
                                ForEach(Array(viewModel.clients.enumerated()), id: \.element.id) { index, client in
                                    let isSelected = selectedClientId == client.id
                                    let isPreviousRowSelected: Bool = {
                                        guard index > 0 else { return false }
                                        return selectedClientId == viewModel.clients[index - 1].id
                                    }()
                                    
                                    ClientRow(
                                        client: client,
                                        isFirst: index == 0,
                                        isLast: index == viewModel.clients.count - 1,
                                        isSelected: isSelected,
                                        isPreviousRowSelected: isPreviousRowSelected
                                    ) {
                                        selectedClientId = client.id
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 180)
                        }
                        
                        
                        continueButtonBar
                            .opacity(formMode == nil ? 1 : 0)
                            .allowsHitTesting(formMode == nil)
                            .frame(maxHeight: .infinity, alignment: .bottom)
                            .padding(.bottom, 10)
                    }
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
                onDeleteTap: { _ in },
                onSaved: {
                    Task {
                        await viewModel.load()
                    }
                    withAnimation(.easeOut(duration: 0.3)) {
                        formMode = nil
                        router.isTabBarHidden = false
                    }
                }
            )
        }
        .task {
            await viewModel.load()
        }
    }
    
    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            
            if viewModel.clients.isEmpty {
                Spacer()
            }
            
            Text("Select Client")
                .font(.sfRounded(size: 22, weight: .semibold))
                .foregroundColor(.appBlack)
            
            Spacer()
            
            Button {
                withAnimation(.easeOut(duration: 0.3)) {
                    formMode = .create
                    router.isTabBarHidden = true
                }
            } label: {
                if !viewModel.clients.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.appBlue)
                        
                        Text("Add New Client")
                            .font(.sfRounded(size: 14, weight: .medium))
                            .foregroundColor(.appBlue)
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .background(Color.lightGray.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .buttonStyle(.plain)
            
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 14)
    }
    
    private var continueButtonBar: some View {
        VStack(spacing: 0) {
            AppButton(text: "Continue", image: .arrowRight) {
                guard let selectedClient = selectedClient else { return }
                router.pushInvoices(.invoiceEditor(mode: .create(client: selectedClient)))
            }
            .disabled(selectedClient == nil)
            .opacity(selectedClient == nil ? 0.50 : 1)
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 80)
            .background(Color.white)
        }
    }
}
