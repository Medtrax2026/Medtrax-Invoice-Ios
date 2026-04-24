//
//  InvoiceLineItem.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 17/03/2026.
//

import Foundation

struct InvoiceLineItem: Codable, Equatable, Hashable, Identifiable {
    var id: UUID = UUID()
    var description: String = ""
    var dateOfService: Date = Date.now
    
    var location: String? = nil
    
    var workType: WorkType = .workDay
    
//    var unit: String = "Day"
    var billingUnit: BillingUnit = .day
    var quantity: Int = 1
    var rate: Double = 0
    
    var mileage: Mileage = Mileage(miles: 0)
    var perDiem: PerDiem? = nil
    
    var bonusPayment: Double = 0
    
    var amount: Double { Double(quantity) * rate }
    
    var mileageAmount: Double {
//        guard let mileage else { return 0 }
        return mileage.miles * mileage.ratePerMile
    }
    
    var bonusAmount: Double {
        max(0, bonusPayment)
    }
    
    var perDiemAmount: Double {
        guard let perDiem else { return 0 }
        return Double(perDiem.days) * perDiem.ratePerDay
    }
    
    var total: Double {
        amount + mileageAmount + perDiemAmount + bonusAmount
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case description
        case location
        case dateOfService
        case workType
        case billingUnit
        case unit
        case quantity
        case rate
        case mileage
        case perDiem
        case bonusPayment
    }
    
    init() {}
    
    init(
        id: UUID = UUID(),
        description: String = "",
        location: String? = nil,
        dateOfService: Date = .now,
        workType: WorkType = .workDay,
        billingUnit: BillingUnit = .day,
        quantity: Int = 1,
        rate: Double = 0,
        mileage: Mileage = Mileage(miles: 0),
        perDiem: PerDiem? = nil,
        bonusPayment: Double = 0
    ) {
        self.id = id
        self.description = description
        self.location = location
        self.dateOfService = dateOfService
        self.workType = workType
        self.billingUnit = billingUnit
        self.quantity = quantity
        self.rate = rate
        self.mileage = mileage
        self.perDiem = perDiem
        self.bonusPayment = bonusPayment
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        
        location = try container.decodeIfPresent(String.self, forKey: .location)
        
        dateOfService = try container.decodeIfPresent(Date.self, forKey: .dateOfService) ?? .now
        workType = try container.decodeIfPresent(WorkType.self, forKey: .workType) ?? .workDay
        
        // CHANGED: first try new billingUnit, then old unit string, else default .day
        if let billingUnit = try container.decodeIfPresent(BillingUnit.self, forKey: .billingUnit) {
            self.billingUnit = billingUnit
        } else if let oldUnit = try container.decodeIfPresent(String.self, forKey: .unit),
                  let mappedUnit = BillingUnit(rawValue: oldUnit) {
            self.billingUnit = mappedUnit
        } else {
            self.billingUnit = .day
        }
        
        quantity = try container.decodeIfPresent(Int.self, forKey: .quantity) ?? 1
        rate = try container.decodeIfPresent(Double.self, forKey: .rate) ?? 0
        
        // CHANGED: old data may not have mileage/perDiem/bonusPayment
        mileage = try container.decodeIfPresent(Mileage.self, forKey: .mileage) ?? Mileage(miles: 0)
        perDiem = try container.decodeIfPresent(PerDiem.self, forKey: .perDiem)
        bonusPayment = try container.decodeIfPresent(Double.self, forKey: .bonusPayment) ?? 0
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(description, forKey: .description)
        try container.encode(location, forKey: .location)
        try container.encode(dateOfService, forKey: .dateOfService)
        try container.encode(workType, forKey: .workType)
        try container.encode(billingUnit, forKey: .billingUnit)
        try container.encode(quantity, forKey: .quantity)
        try container.encode(rate, forKey: .rate)
        try container.encode(mileage, forKey: .mileage)
        try container.encodeIfPresent(perDiem, forKey: .perDiem)
        try container.encode(bonusPayment, forKey: .bonusPayment)
    }
    
    func toRealm() -> RealmLineItemObject {
        let object = RealmLineItemObject()
        object.id = id
        object.itemDescription = description
        object.location = location
        object.dateOfService = dateOfService
        object.workTypeRawValue = workType.rawValue
        object.billingUnitRawValue = billingUnit.rawValue
        object.quantity = quantity
        object.rate = rate
        object.mileageMiles = mileage.miles
        object.mileageRatePerMile = mileage.ratePerMile
        object.perDiemDays = perDiem?.days
        object.perDiemRatePerDay = perDiem?.ratePerDay
        object.bonusPayment = bonusPayment
        return object
    }

}
