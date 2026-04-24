//  ClientFormView.swift
//  Medtrax
//
//  Created by Hammad on 03/03/2026.
//

import SwiftUI

struct ClientSheetView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    let isPresented: Bool
    let mode: ClientFormMode
    let onClose: () -> Void
    let onDeleteTap: (Client) -> Void
    let onSaved: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            if isPresented {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            onClose()
                        }
                    }
                
                
                ClientFormView(
                    mode: mode,
                    clientRepo: container.clientRepo,
                    invoiceRepo: container.invoiceRepo,
                    onClose: onClose,
                    onDeleteTap: onDeleteTap,
                    onSaved: onSaved
                )
                .transition(.move(edge: .bottom))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
}

private struct ClientFormView: View {
    
    @StateObject private var viewModel: ClientFormViewModel
    
    let onClose: () -> Void
    let onDeleteTap: (Client) -> Void
    let onSaved: () -> Void
    
    @FocusState private var focusedField: AnyHashable?
    
    init(
        mode: ClientFormMode,
        clientRepo: ClientRepository,
        invoiceRepo: InvoiceRepository,
        onClose: @escaping () -> Void,
        onDeleteTap: @escaping (Client) -> Void,
        onSaved: @escaping () -> Void
    ) {
        _viewModel = StateObject(
            wrappedValue: ClientFormViewModel(
                mode: mode,
                clientRepo: clientRepo,
                invoiceRepo: invoiceRepo
            )
        )
        self.onClose = onClose
        self.onDeleteTap = onDeleteTap
        self.onSaved = onSaved
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color(.systemGray4))
                .frame(width: 56, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 18)
            
            HStack {
                Button {
                    onClose()
                } label: {
                    Image(.blueCross)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                
                Spacer()
                
                Text(viewModel.mode.title)
                    .font(.sfRounded(size: 30, weight: .semibold))
                    .foregroundColor(.appBlack)
                
                Spacer()
                
                BlueCircleButton(
                    image: .whiteTick,
                    imageWidth: .width * 0.04,
                    imageHeight: .height * 0.023,
                    buttonWidth: .width * 0.12,
                    buttonHeight: .height * 0.04
                ) {
                    Task {
                        guard !viewModel.isSaving else { return }
                        let didSave = await viewModel.save()
                        if didSave {
                            onSaved()
                        }
                    }
                }
                .disabled(viewModel.isSaving)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 18)
            
            // UPDATED: wrap content in ScrollViewReader for auto-scroll on focus change
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        VStack(spacing: 12) {
                            FormTextField(
                                title: "Client Name",
                                placeholder: "",
                                text: $viewModel.name,
                                isRequired: true,
                                showValidation: viewModel.didTapSave,
                                focusID: AnyHashable(ClientField.clientName), // UPDATED
                                focusedField: $focusedField // UPDATED
                            )
                            
                            FormTextField(
                                title: "Contact Person",
                                placeholder: "Michael",
                                text: $viewModel.contactPerson,
                                focusID: AnyHashable(ClientField.contactPerson),
                                focusedField: $focusedField
                            )
                            
                            FormTextField(
                                title: "Contact Email",
                                placeholder: "billing@example.com",
                                text: $viewModel.email,
                                showValidation: viewModel.didTapSave,
                                keyboardType: .emailAddress,
                                errorText: viewModel.email.isEmpty ? nil : viewModel.visibleError(for: .email),
                                focusID: AnyHashable(ClientField.contactEmail), // UPDATED
                                focusedField: $focusedField // UPDATED
                            )
                            
                            FormTextField(
                                title: "Contact Number",
                                placeholder: "(123) 456 -7890",
                                text: $viewModel.phone,
                                showValidation: viewModel.didTapSave,
                                keyboardType: .phonePad,
                                errorText: viewModel.phone.isEmpty ? nil : viewModel.visibleError(for: .phone),
                                focusID: AnyHashable(ClientField.contactNumber), // UPDATED
                                focusedField: $focusedField // UPDATED
                            )
                            
                            FormTextField(
                                title: "Notes",
                                placeholder: "Notes here...",
                                text: $viewModel.notes,
                                axis: .vertical,
                                minHeight: 120,
                                focusID: AnyHashable(ClientField.clientNotes), // UPDATED
                                focusedField: $focusedField // UPDATED
                            )
                        }
                        .padding(16)
                        .background(Color.lightGray.opacity(0.45))
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        
                        if viewModel.mode.showsDelete, let editingClient = viewModel.editingClient {
                            Button {
                                onDeleteTap(editingClient)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(.binRed)
                                        .font(.system(size: 16, weight: .semibold))
                                    
                                    Text("Delete Client")
                                        .font(.sfRounded(size: 16, weight: .medium))
                                }
                                .foregroundColor(.appRed)
                                .padding(.horizontal, 14)
                                .frame(height: 35)
                                .background(Color.lightGray.opacity(0.45))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively) // UPDATED
                .safeAreaInset(edge: .bottom) {
                    Color.clear.frame(height: .height * 0.38)
                }
                .onChange(of: focusedField) { _, newField in
                    guard let newField else { return }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            proxy.scrollTo(newField, anchor: .center) // UPDATED
                        }
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            UIApplication.closeKeyboard()
        }
        .frame(maxWidth: .infinity)
        .frame(height: .height * 0.88)
        .background(Color.white)
        .clipShape(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
        )
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
