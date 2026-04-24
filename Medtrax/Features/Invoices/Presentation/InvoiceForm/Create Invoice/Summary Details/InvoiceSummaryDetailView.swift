//
//  InvoiceSummaryDetailView.swift
//  Medtrax
//
//  Created by Hammad on 06/03/2026.
//

import SwiftUI

struct InvoiceSummaryDetailView: View {
    
    @EnvironmentObject private var router: Router
    @EnvironmentObject private var container: AppContainer
    
    @Environment(\.dismiss) private var dismiss
    @State var showPopUp = false
    
//    @ObservedObject var vm: InvoiceFormViewModel
    @StateObject private var vm: InvoiceSummaryDetailViewModel
    
    init(invoice: Invoice, invoiceRepo: InvoiceRepository) {
        self._vm = StateObject(
            wrappedValue: InvoiceSummaryDetailViewModel(
                invoice: invoice,
                invoiceRepo: invoiceRepo
            )
        )
    }
    
    var body: some View {
        let invoice = vm.invoice
        ZStack {
            ZStack(alignment: .bottom) {
                Color.white.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    navBar
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            InvoiceDetailsCard(
                                invoice: invoice,
                                clientRepo: container.clientRepo
                            )
                        }
                        .padding(.bottom, 70)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 12)
                    .padding(.bottom, 110)
                }
                bottomButtonsBar
            }
            
            if showPopUp {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                
                CustomPopUp(
                    value: .invoiceSummaryDetail,
                    buttonAction: {
                        self.showPopUp = false
                        router.popToRootCreateInvoice()
                    }
                )
                .padding(.horizontal, 35)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Nav Bar
    private var navBar: some View {
        HStack(spacing: 15) {
            Button(action: { dismiss() }) {
                Image(.backArrow)
                    .renderingMode(.template)
                    .foregroundColor(.appBlack)
            }
            
            Text("Invoice Details")
                .font(.sfRounded(size: 18, weight: .semibold))
                .foregroundColor(.appBlack)
            
            Spacer()
            
//            Button {
//                router.popToInvoiceEditorKeepingDraft()
//            } label: {
//                HStack(spacing: 8) {
//                    Image(.bluePencil)
//                    Text("Edit")
//                        .font(.sfRounded(size: 14, weight: .medium))
//                }
//                .foregroundColor(.appBlue)
//                .padding(.horizontal, 14)
//                .frame(height: 34)
//                .background(Color.lightGray.opacity(0.35))
//                .clipShape(RoundedRectangle(cornerRadius: 12))
//            }
//            .buttonStyle(.plain)
            
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white)
    }
    
    
    private func totalsRow(_ title: String, _ value: Double, bold: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(.sfRounded(size: bold ? 16 : 14, weight: bold ? .semibold : .medium))
                .foregroundColor(.appBlack)
            Spacer()
            Text(String(format: "$%.2f", value))
                .font(.sfRounded(size: bold ? 16 : 14, weight: bold ? .semibold : .medium))
                .foregroundColor(.appBlack)
        }
    }
    
    private var bottomButtonsBar: some View {
        VStack(spacing: 12) {
            
            Button {
                Task {
                    let ok = await vm.save(isDraft: true)
                    if ok {
                        self.showPopUp = true
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    Spacer()
                    if vm.isLoading {
                        ButtonLoader(loaderColor: .appBlue ,size: 20, lineWidth: 3)
                    }
                    else {
                        Text("Save as Draft")
                            .font(.sfRounded(size: 20, weight: .semibold))
                            .foregroundColor(.appBlue)
                        
                        Image(.blueCheckmark)
                    }
                    Spacer()
                }
                .frame(height: 60)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.appBlue, lineWidth: 1.6)
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 6)
            }
            .buttonStyle(.plain)
            
            // 2) Send Invoice (use AppButton)
            AppButton(text: "Send Invoice", image: .arrowRight) {
                // TODO: send flow later
            }
            .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 8)
            
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 18)
        .background(Color.white)
    }
    
}
