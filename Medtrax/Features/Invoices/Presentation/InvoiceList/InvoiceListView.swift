//
//  InvoiceListView.swift
//  MedTrax
//
//  Created by Hamza Hashmi on 24/02/2026.
//


import SwiftUI

struct InvoiceListView: View {
    
    @EnvironmentObject private var router: Router
    
    @StateObject private var viewModel: InvoiceListViewModel
    private let invoiceRepo: InvoiceRepository
    
    @State private var selectedFilter: InvoiceStatus = .all
    
    private var invoices: [Invoice] {
        switch selectedFilter {
        case .all:
            viewModel.invoices
        case .paid:
            viewModel.paidInvoices
        case .overdue:
            viewModel.overDueInvoices
        }
    }
    
    init(invoiceRepo: InvoiceRepository, clientRepo: ClientRepository) {
        self.invoiceRepo = invoiceRepo
        _viewModel = StateObject(
            wrappedValue: InvoiceListViewModel(
                invoiceRepo: invoiceRepo,
                clientRepo: clientRepo
            )
        )
    }
    
    var body: some View {
        
        VStack(spacing: 0) {
            
            InvoiceFilterComponent(selectedFilter: $selectedFilter, width: UIScreen.main.bounds.width - 60)
                .padding(.top, 30)
            Spacer()
            if invoices.isEmpty {
                VStack(spacing: 0) {
                    //                    ContentUnavailableView(
                    //                        "No \(selectedFilter.rawValue) Invoices",
                    //                        image: "invoice-empty-state",
                    //                        description: Text("Great! All invoices are up to date")
                    //                    )
                    Image(.invoiceEmptyState)
                        .padding(.bottom, 20)
                    
                    Group {
                        Text("\(selectedFilter.rawValue) ")
                        
                        + Text("Invoices")
                            .foregroundStyle(.appBlue)
                    }
                    .font(.sfRounded(size: 30, weight: .semibold))
                    .padding(.bottom, 10)
                    
                    Group {
                        if selectedFilter == .all {
                            Text("Great! All invoices are up to date")
                        }
                        else if selectedFilter == .paid {
                            Text("Awesome! These invoices are fully settled")
                        }
                        
                        else if selectedFilter == .overdue {
                            Text("Nice! You don't have any overdue invoices.")
                        }
                    }
                    .font(.sfRounded(size: 16, weight: .regular))
                    .foregroundStyle(.appGray)
                }
                .frame(maxHeight: .infinity, alignment: .center)
            }
            else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(invoices) { invoice in
                            let client = viewModel.clients.first(where: { $0.id == invoice.clientId })
                            Button {
                                router.pushInvoices(.invoiceDetail(invoice: invoice))
                            } label: {
                                InvoiceRow(invoice: invoice, client: client, isLoading: viewModel.updatingInvoiceId == invoice.id) { isPaid in
                                    viewModel.changeStatus(invoice: invoice, isPaid: isPaid)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 80)
                }
            }
        }
        .animation(.bouncy, value: invoices)
        .task({
            await viewModel.refreshData()
        })
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Invoices")
                    .font(.sfRounded(size: 30, weight: .semibold))
            }
        }
    }
}
