//
//  InvoiceFormView.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//

import SwiftUI

struct InvoiceFormView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    let mode: InvoiceEditorMode
    
    var body: some View {
        InvoiceCreateView(
            vm: InvoiceFormViewModel(
                invoiceRepo: container.invoiceRepo,
                mode: mode
            )
        )
    }
}

private struct InvoiceCreateView: View {
    
    @EnvironmentObject private var container: AppContainer
    @EnvironmentObject private var router: Router
    @Environment(\.dismiss) private var dismiss
    
    @StateObject var vm: InvoiceFormViewModel
    
    @State private var showIssueDatePicker = false
    @State private var showDueDatePicker = false
    
    @State private var didTapContinue = false
    
    var body: some View {
        VStack(spacing: 0) {
            
            BackButtonTitle(title: vm.mode.navTitle)
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 14)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        
                        invoiceNumberField(
                            text: vm.isGeneratingInvoiceNumber ? "Generating..." : vm.invoice.invoiceNumber
                        )
                        
                        HStack(spacing: 12) {
                            InvoiceInlineDateField(
                                title: "Issue Date",
                                date: $vm.invoice.issueDate,
                                isPresented: $showIssueDatePicker,
                                autoCloseOnSelection: true,
                                onDateSelected: {
                                    showDueDatePicker = true
                                }
                            )
                            InvoiceInlineDateField(
                                title: "Due Date",
                                date: $vm.invoice.dueDate,
                                isPresented: $showDueDatePicker
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Notes (Optional)")
                                .font(.sfRounded(size: 14, weight: .medium))
                            
                            TextEditor(text: $vm.invoice.footerNote)
                                .font(.sfRounded(size: 15, weight: .medium))
                                .foregroundColor(.appBlack)
                                .scrollContentBackground(.hidden)
                                .frame(height: 110)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.stroke, lineWidth: 1)
                                )
                        }
                        
                    }
                    .padding(16)
                    .background(Color.lightGray.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    
                    Spacer(minLength: 90)
                }
            }
            
            .onTapGesture {
                UIApplication.closeKeyboard()
            }
            
            AppButton(text: vm.mode.buttonText, image: .arrowRight, isLoading: vm.isLoading) {
                didTapContinue = true
                guard !vm.isGeneratingInvoiceNumber else { return }
//                guard Validation.required(vm.invoice.invoiceNumber) else { return }
                do {
                    try vm.validateDate()
                    switch vm.mode {
                    case .create:
                        router.pushInvoices(.lineItemsEditor(invoice: vm.invoice, mode: .createInvoice))
                    case .fullEdit:
                        router.pushInvoices(.lineItemsEditor(invoice: vm.invoice, mode: .edit(selectedItemIndex: 0)))
                    case .quickEdit:
                        Task {
                            if await vm.save(isDraft: vm.invoice.isDraft) {
                                dismiss()
                            }
                        }
                    }
                }
                catch {
                    AlertManager.shared.showAlert(message: error)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
        }
        .navigationBarBackButtonHidden()
        .environmentObject(vm)
        .task {
            await vm.loadInvoiceNumberIfNeeded()
        }
        .onChange(of: vm.invoice.issueDate) { _, _ in
            Task { await vm.refreshInvoiceNumberForIssueDateChange() }
        }
    }
    @ViewBuilder
    func invoiceNumberField(text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Invoice Number")
                .font(.sfRounded(size: 14, weight: .medium))
                .foregroundColor(.appBlack)
            
            HStack {
                Text(text)
                    .font(.sfRounded(size: 15, weight: .medium))
                    .foregroundColor(vm.invoice.invoiceNumber.isEmpty ? .appGray : .appBlack)
                
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 56)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
        }
    }
}
