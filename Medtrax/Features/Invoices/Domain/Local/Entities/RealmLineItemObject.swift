//
//  RealmLineItemObject.swift
//  Medtrax
//
//  Created by Hamza Alam Hashmi on 19/03/2026.
//

import Foundation
import RealmSwift

final class RealmLineItemObject: EmbeddedObject {
    @Persisted var id: UUID = UUID()
    @Persisted var itemDescription: String = ""
    @Persisted var dateOfService: Date = .now
    @Persisted var location: String? = nil
    @Persisted var workTypeRawValue: String = WorkType.workDay.rawValue
    @Persisted var billingUnitRawValue: String = BillingUnit.day.rawValue
    @Persisted var quantity: Int = 1
    @Persisted var rate: Double = 0
    @Persisted var mileageMiles: Double = 0
    @Persisted var mileageRatePerMile: Double = 0.67
    @Persisted var perDiemDays: Int?
    @Persisted var perDiemRatePerDay: Double?
    @Persisted var bonusPayment: Double = 0
    
    func toDomain() -> InvoiceLineItem {
        InvoiceLineItem(
            id: id,
            description: itemDescription,
            location: location,
            dateOfService: dateOfService,
            workType: WorkType(rawValue: workTypeRawValue) ?? .workDay,
            billingUnit: BillingUnit(rawValue: billingUnitRawValue) ?? .day,
            quantity: quantity,
            rate: rate,
            mileage: Mileage(
                miles: mileageMiles,
                ratePerMile: mileageRatePerMile
            ),
            perDiem: makePerDiem(),
            bonusPayment: bonusPayment
        )
    }
    
    func makePerDiem() -> PerDiem? {
        guard let days = perDiemDays, let ratePerDay = perDiemRatePerDay else {
            return nil
        }
        
        return PerDiem(days: days, ratePerDay: ratePerDay)
    }
}
