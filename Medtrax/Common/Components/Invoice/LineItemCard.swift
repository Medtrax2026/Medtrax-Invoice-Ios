//
//  LineItemCard.swift
//  Medtrax
//
//  Created by Muhammad Hadi on 13/03/2026.
//

import SwiftUI

struct LineItemCard: View {
    
    @Binding var lineItem: InvoiceLineItem
    
    @State private var isMileageEnabled: Bool
    @State private var isPerDiemEnabled: Bool
    @State private var isBonusEnabled: Bool
    
    let shouldValidateRow: Bool
    let itemsCount: Int
    let index: Int
    let removeCallback: () -> Void
    let addCallback: () -> Void
    let dateChanged: () -> Void
        
    let focusedField: FocusState<AnyHashable?>.Binding
    
    enum DescriptionOptions: String, CaseIterable {
        case professionalService = "Professional Services"
        case callCoverage = "Call Coverage"
        case travelDay = "Travel Day"
        case other = "Other"
    }
    
    private let descriptionOptions = DescriptionOptions.allCases
    
    @State private var wasProfessionalServicesSelected = false
    
    init(
        lineItem: Binding<InvoiceLineItem>,
        shouldValidateRow: Bool,
        itemsCount: Int,
        index: Int,
        focusedField: FocusState<AnyHashable?>.Binding,
        removeCallback: @escaping () -> Void,
        addCallback: @escaping () -> Void,
        dateChanged: @escaping () -> Void,
    ) {
        self._lineItem = lineItem
        self.shouldValidateRow = shouldValidateRow
        self.itemsCount = itemsCount
        self.index = index
        self.focusedField = focusedField
        self.removeCallback = removeCallback
        self.addCallback = addCallback
        self.dateChanged = dateChanged
        self.isMileageEnabled = lineItem.wrappedValue.mileage.miles != 0
        self.isPerDiemEnabled = lineItem.perDiem.wrappedValue != nil
        self.isBonusEnabled = lineItem.bonusPayment.wrappedValue != 0
    }
    
    private func focusID(_ field: InvoiceField) -> AnyHashable {
        AnyHashable(InvoiceRowFocusID(row: index, field: field))
    }
    
    var body: some View {
        
        VStack(spacing: 14) {
            
            if itemsCount > 1 {
                HStack {
                    Spacer()
                    RemoveButton(callBack: removeCallback)
                }
            }
            
            RequiredFieldsSection()
            
            AdditionalReimbursementsSection()
            
            TotalAmountSection()
            
            if index == itemsCount - 1 {
                PlusButton(title: "Add Line Items", callBack: addCallback)
            }
            
        }
        .dismissKeyboardOnTap()
        .padding(16)
        .background(Color.lightGray.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 18)
        .onAppear {
            wasProfessionalServicesSelected = isProfessionalServices(lineItem.description)
        }
        .onChange(of: isPerDiemEnabled) { oldValue, newValue in
            if newValue {
                if lineItem.perDiem == nil {
                    lineItem.perDiem = PerDiem()
                }
            } else {
                lineItem.perDiem = nil
            }
        }
        .onChange(of: isMileageEnabled) { oldValue, newValue in
            if newValue {
                if lineItem.mileage.miles == 0,
                   lineItem.mileage.ratePerMile == 0 {
                    lineItem.mileage = Mileage(miles: 0, ratePerMile: 0.67)
                }
            } else {
                lineItem.mileage = Mileage(miles: 0, ratePerMile: 0.67)
            }
        }
        .onChange(of: isBonusEnabled) { oldValue, newValue in
            if !newValue {
                lineItem.bonusPayment = 0
            }
        }
        .onChange(of: lineItem.dateOfService) { oldValue, newValue in
            dateChanged()
        }
    }
    
    @ViewBuilder
    func RequiredFieldsSection() -> some View {
        DropdownTextField(
            title: "Description*",
            placeholder: "Select Description",
            text: $lineItem.description,
            options: descriptionOptions.map(\.rawValue),
            errorText: shouldValidateRow && lineItem.description.trimmed().isEmpty
            ? "Required*"
            : nil,
            onTextChanged: { newValue in
                handleDescriptionChange(newValue)
            },
            focusID: AnyHashable(InvoiceField.otherDescription),
            focusedField: focusedField
        )
        
        InvoiceInlineDateField(
            title: "Date of Service",
            date: $lineItem.dateOfService
        )
        
        CustomTextField(
            title: "Location(Optional)",
            placeholder: "Enter location",
            text: Binding(
                get: { lineItem.location ?? "" },
                set: { newValue in
                    let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    lineItem.location = trimmed.isEmpty ? nil : newValue
                }
            ),
            field: focusID(.location),
            focusedField: focusedField
        )
        
        InvoiceInlineDropdownField(
            title: "Work Type",
            selection: Binding(
                get: { lineItem.workType },
                set: { newWorkType in
                    // block work type selection for travel day services, only travel day is allowed for travel services
                    if lineItem.description == DescriptionOptions.travelDay.rawValue {
                        return
                    }
                    lineItem.workType = newWorkType
                    
                    let currentUnit = lineItem.billingUnit
                    let allowedUnits = newWorkType.allowedBillingUnits
                    
                    if !allowedUnits.contains(currentUnit) {
                        lineItem.billingUnit = newWorkType.defaultBillingUnit
                    }
                }
            )
        )
        .disabled(lineItem.description == DescriptionOptions.travelDay.rawValue)
        
        HStack(alignment: .top, spacing: 12) {
            DropdownTextField(
                title: "Unit",
                placeholder: "Select Unit",
                text: Binding(
                    get: { lineItem.billingUnit.rawValue },
                    set: { newValue in
                        if let unit = BillingUnit(rawValue: newValue) {
                            lineItem.billingUnit = unit
                        }
                    }
                ),
                options: lineItem.workType.allowedBillingUnits.map(\.rawValue)
            )
            
            FormTextField(
                title: "Quantity",
                placeholder: "1",
                text: Binding(
                    get: { String(lineItem.quantity) },
                    set: { newVal in
                        let filtered = newVal.filter(\.isNumber)
                        lineItem.quantity = max(1, Int(filtered) ?? 1)
                    }
                ),
                isRequired: false,
                showOptionalText: false,
                showValidation: shouldValidateRow,
                keyboardType: .numberPad,
                focusID: focusID(.quantity),
                focusedField: focusedField
            )
            
            MoneyTextField(
                title: "Rate",
                value: $lineItem.rate,
                isRequired: true,
                showValidation: shouldValidateRow,
                focusID: focusID(.rate),
                focusedField: focusedField
            )
        }
        
        let amount = lineItem.amount
        HStack {
            Text("Amount")
                .font(.sfRounded(size: 14, weight: .regular))
                .foregroundColor(.appGray)
            Spacer()
            Text(String(format: "$%.2f", amount))
                .font(.sfRounded(size: 14, weight: .semibold))
                .foregroundColor(.appBlack)
        }
        .padding(.top, 4)
    }
    
    @ViewBuilder
    private func AdditionalReimbursementsSection() -> some View {
        
        VStack(alignment: .leading, spacing: 4) {
            Text("Additional Reimbursements")
                .font(.sfRounded(size: 16, weight: .semibold))
                .foregroundStyle(.appBlack)
            
            Text("(Optional: Add Mileage, Per Diem, or Bonus)")
                .font(.sfRounded(size: 13, weight: .regular))
                .foregroundStyle(.appGray)
        }
        
        ReimbursementSection(
            title: "Add Mileage",
            isOn: $isMileageEnabled
        ) {
            StepperMileageBlock(
                item: $lineItem,
                showDescription: false,
                removeCallBack: nil,
                isHorizontal: true,
                rowIndex: index, // UPDATED
                focusedField: focusedField
            )
        }
        .animation(.linear, value: isMileageEnabled)
        
        HStack {
            Text("Subtotal")
                .font(.sfRounded(size: 14, weight: .semibold))
            Spacer()
            Text(String(format: "$%.2f", lineItem.mileageAmount))
                .font(.sfRounded(size: 14, weight: .semibold))
        }
        .padding(.top, 6)
        
        Divider()
            .padding(.vertical, 8)
        
        ReimbursementSection(
            title: "Add Per Diem",
            isOn: $isPerDiemEnabled
        ) {
            StepperPerDiemBlock(
                showDescription: false,
                item: $lineItem,
                isHorizontal: true,
                removeCallBack: nil,
                rowIndex: index,
                focusedField: focusedField
            )
        }
        .animation(.linear, value: isPerDiemEnabled)
        
        
        HStack {
            Text("Subtotal")
                .font(.sfRounded(size: 14, weight: .semibold))
            Spacer()
            Text(String(format: "$%.2f", lineItem.perDiemAmount))
                .font(.sfRounded(size: 14, weight: .semibold))
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
        
        Divider()
            .padding(.vertical, 8)
        
        ReimbursementSection(
            title: "Add Bonus Payment",
            isOn: $isBonusEnabled
        ) {
            StepperBonusPaymentBlock(
                item: $lineItem,
                showDescription: false,
                removeCallBack: nil,
                rowIndex: index,
                focusedField: focusedField
            )
        }
        .animation(.linear, value: isBonusEnabled)
        
        HStack {
            Text("Subtotal")
                .font(.sfRounded(size: 14, weight: .semibold))
            Spacer()
            Text(String(format: "$%.2f", lineItem.bonusAmount))
                .font(.sfRounded(size: 14, weight: .semibold))
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
    }
    
    // CHANGED: content always visible, only disabled when toggle is off
    @ViewBuilder
    private func ReimbursementSection<Content: View>(
        title: String,
        isOn: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: isOn) {
                Text(title)
                    .font(.sfRounded(size: 16, weight: .medium))
                    .foregroundStyle(.appBlack)
            }
            .toggleStyle(SwitchToggleStyle(tint: .appBlue))
            
            content()
                .disabled(!isOn.wrappedValue)
                .allowsHitTesting(isOn.wrappedValue)
                .opacity(isOn.wrappedValue ? 1 : 0.55)
        }
    }
    
    @ViewBuilder
    func TotalAmountSection() -> some View {
        HStack {
            let amount = lineItem.total
            Text("Total")
                .font(.sfRounded(size: 14, weight: .regular))
                .foregroundColor(.appGray)
            
            Spacer()
            
            Text(String(format: "$%.2f", amount))
                .font(.sfRounded(size: 14, weight: .semibold))
                .foregroundColor(.appBlack)
        }
        .padding(.top, 4)
    }
    
    // MARK: - Description Handling
    
    private func handleDescriptionChange(_ newValue: String) {
        let isProfessional = DescriptionOptions(rawValue: newValue) == .professionalService//isProfessionalServices(newValue)
        let isTravelDay = DescriptionOptions(rawValue: newValue) == .travelDay
        if isProfessional {
            applyProfessionalServicesDefaults()
            wasProfessionalServicesSelected = true
        }
        else if isTravelDay {
            lineItem.workType = .travelDay
        }
        else if wasProfessionalServicesSelected {
            resetDefaultsAfterProfessionalServicesRemoval()
            wasProfessionalServicesSelected = false
        }
    }
    
    private func isProfessionalServices(_ value: String) -> Bool {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() == "professional services"
    }
    
    private func applyProfessionalServicesDefaults() {
        lineItem.workType = .workDay
        lineItem.billingUnit = .hour
        lineItem.quantity = 8
    }
    
    private func resetDefaultsAfterProfessionalServicesRemoval() {
        lineItem.billingUnit = lineItem.workType.defaultBillingUnit
        lineItem.quantity = 1
    }
}
