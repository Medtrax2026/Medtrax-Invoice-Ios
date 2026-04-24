//
//  InvoiceDetailView.swift
//  MedTrax
//
//  Created by Hammad Tahir on 24/02/2026.
//

import SwiftUI
import PDFKit

struct InvoiceDetailView: View {
    
    @EnvironmentObject private var container: AppContainer
    
    @EnvironmentObject private var router: Router
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var showDeletePopup = false
    @State private var isDeleting = false

    @StateObject private var vm: InvoiceDetailViewModel
    
    @State private var isPreparing = false
    
    @State private var shareItem: ShareItem? = nil
    
    private var invoice: Invoice { vm.invoice }
    
    init(invoice: Invoice, invoiceRepo: InvoiceRepository, session: SessionStore) {
        _vm = StateObject(
            wrappedValue: InvoiceDetailViewModel(
                invoice: invoice,
                invoiceRepo: invoiceRepo,
                session: session
            )
        )
    }
    
    var body: some View {
        ZStack() {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                navBar

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        InvoiceDetailsCard(
                            invoice: invoice,
                            clientRepo: container.clientRepo,
                            onTapLineItem: { item in
                                let index = invoice.lineItems.firstIndex(where: { $0.id == item.id }) ?? 0
                                router.pushInvoices(.lineItemsEditor(invoice: invoice, mode: .edit(selectedItemIndex: index)))
                            }
                        )
                    }
                    .padding(.horizontal, 26)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
            }

            // Bottom button (Send Invoice)
            VStack {
                Spacer()
                AppButton(text: "Send Invoice", image: .arrowRight) {
                    exportPDF()
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 18)
                .background(Color.white)
            }
            
            BlueCircleButton(image: .whiteplus) {
                router.pushInvoices(.lineItemsEditor(invoice: invoice, mode: .add))
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 100)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            

            // Delete popup overlay
            if showDeletePopup {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { showDeletePopup = false }

                RedPopUp(
                    image: .bin,
                    title: "Delete Invoice",
                    subtitle: "This action cannot be undone. This will permanently delete invoice \(invoice.invoiceNumber.isEmpty ? "—" : invoice.invoiceNumber).",
                    buttonText: "Yes, delete it",
                    onCancel: { showDeletePopup = false },
                    action: {
                        guard !isDeleting else { return }
                        isDeleting = true
                        Task {
                            do {
                                try await container.invoiceRepo.delete(invoice: invoice)
                                isDeleting = false
                                showDeletePopup = false
                                dismiss() // back to list
                            } catch {
                                isDeleting = false
                                showDeletePopup = false
                                AlertManager.shared.showAlert(message: error)
                            }
                        }
                    }
                )
            }
        }
        .navigationBarHidden(true)
        .overlay {
            if isPreparing {
                Color.black.ignoresSafeArea().opacity(0.45)
                ProgressView("Preparing PDF")
            }
        }
        .sheet(item: $shareItem) { item in
            ExportShareSheet(items: [item.url]) 
        }
    }
    
    private var navBar: some View {
        HStack(spacing: 12) {
            
            BackButtonTitle(title: "Invoice Details")
            
            Spacer()

            // 3-dot menu
            Menu {
                Button {
                    router.pushInvoices(.invoiceEditor(mode: .fullEdit(invoice: invoice)))
                } label: {
                    Label("Edit", image: "bluePencil") // or Image(.bluePencil) if you prefer
                        .foregroundStyle(Color.lightBlue)
                }

                Button {
                    exportPDF()
                } label: {
                    Label("Export as PDF", systemImage: "arrow.down.doc")
                }

                Button(role: .destructive) {
                    showDeletePopup = true
                } label: {
                    Label("Delete Invoice", image: "binRed")
                    // or Image(.binRed)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .rotationEffect(.degrees(90)) // makes it vertical dots like design
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.appBlack)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)


        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white)
    }
    
    func exportPDF() {
        isPreparing = true
        Task {
            if let user = vm.userModel, let pdfURL = InvoicePDFExporter.export(invoice, user: user) {
                await MainActor.run {
                    shareItem = ShareItem(url: pdfURL)
                    isPreparing = false
                }
            }
        }
    }
}
