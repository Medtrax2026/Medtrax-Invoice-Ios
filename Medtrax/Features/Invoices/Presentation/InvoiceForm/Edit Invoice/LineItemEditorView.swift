//
//  EditInvoiceItemView.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 13/03/2026.
//

import SwiftUI

struct LineItemEditorView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @StateObject var vm: LineItemEditorViewModel
    
    @EnvironmentObject private var router: Router
    
    @FocusState private var focusedField: AnyHashable?
    
    @State private var isKeyboardVisible = false
    
    init(invoice: Invoice, mode: LineItemEditor, invoiceRepo: InvoiceRepository) {
        self._vm = StateObject(
            wrappedValue: LineItemEditorViewModel(
                invoice: invoice,
                mode: mode,
                invoiceRepo: invoiceRepo
            )
        )
    }
    
    
    var body: some View {
        AppBackgroundView {
            VStack(spacing: 0) {
                header(title: vm.mode.navTitle)
                
                KeyboardAwareScrollView(focusedField: $focusedField, bottomPadding: focusedField == nil ? 0 : 300) { proxy in
                    VStack(spacing: 0) {
                        ForEach(vm.invoice.lineItems.indices, id: \.self) { index in
                            let lineItem = $vm.invoice.lineItems[index]
                            LineItemCard(
                                lineItem: lineItem,
                                shouldValidateRow: shouldValidateRow(index),
                                itemsCount: vm.invoice.lineItems.count, // hide remove + add buttons
                                index: index,
                                focusedField: $focusedField,
                                removeCallback: {
                                    withAnimation {
                                        _ = vm.invoice.lineItems.remove(at: index)
                                    }
                                },
                                addCallback: {
                                    let nextDate = vm.invoice.getNextLineItemDate() ?? Date.distantFuture
                                    vm.invoice.lineItems.append(InvoiceLineItem(dateOfService: nextDate))
                                    UIApplication.closeKeyboard()
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        withAnimation(.easeIn) {
                                            proxy.scrollTo(vm.invoice.lineItems.count - 1, anchor: .top)
                                        }
                                    }
                                },
                                dateChanged: {
                                    _ = vm.validateLineItems()
                                }
                            )
                            .padding(.bottom, 16)
                            .id(index)
                        }
                    }
                    .padding(.vertical, 12)
                    .onAppear {
                        print("Focused Field Stack: \(String(describing: focusedField))")
                        switch vm.mode {
                        case .add:
                            let nextDate = vm.invoice.getNextLineItemDate() ?? Date.distantFuture
                            vm.invoice.lineItems.append(InvoiceLineItem(dateOfService: nextDate))
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.smooth) {
                                    proxy.scrollTo(vm.invoice.lineItems.count - 1, anchor: .top)
                                }
                            }
                        case .edit(let selectedItemIndex):
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.smooth(duration: 0.5)) {
                                    proxy.scrollTo(selectedItemIndex, anchor: .top)
                                }
                            }
                        case .createInvoice:
                            break
                        }
                    }
                }
                
                if !isKeyboardVisible {
                    AppButton(text: vm.mode.buttonTitle, image: .checkmarkCircleWhite, isLoading: vm.isLoading) {
                        Task {
                            await vm.save(router: router, dismiss: {
                                router.popToRootUntilInvoiceDetail()
                            })
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
                }
            }
        }
        .dismissKeyboardOnTap()
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
//            withAnimation(.easeInOut(duration: 0.25)) {
                isKeyboardVisible = true
//            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
//            withAnimation(.easeInOut(duration: 0.25)) {
                isKeyboardVisible = false
//            }
        }
        .navigationBarBackButtonHidden()
    }
    
    private func header(title: String) -> some View {
        BackButtonTitle(title: title)
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 14)
    }
    
    private func shouldValidateRow(_ index: Int) -> Bool {
        guard vm.didTapSave else { return false }
        guard let maxIndex = vm.validateUpToIndex else { return true } // fallback
        return index <= maxIndex
    }
}
