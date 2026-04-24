//
//  InvoiceLineItem.swift
//  MedTrax
//
//  Created by Hammad Tahir on 24/02/2026.
//

import SwiftUI

// MARK: - Share Sheet
struct ExportShareSheet: UIViewControllerRepresentable {
    @Environment(\.dismiss) private var dismiss
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        vc.completionWithItemsHandler = .some({ _, dismissed, _, _ in
            if dismissed {
                dismiss()
            }
        })
        return vc
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// MARK: - PDF Exporter

enum InvoicePDFExporter {

    static func export(_ invoice: Invoice, user: UserModel, fileName: String = "Invoice") -> URL? {
        let pdfData = buildPDF(for: invoice, user: user)

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(fileName).pdf")

        do {
            try pdfData.write(to: outputURL)
            return outputURL
        } catch {
            return nil
        }
    }
    
//    static func warmUpCaches() {
//        DispatchQueue.global(qos: .utility).async {
//            // warm currency formatter
//            _ = 0.0.asCurrency()
//            _ = UIFont.systemFont(ofSize: 11)
//            _ = UIFont.boldSystemFont(ofSize: 12)
//            // warm a tiny PDF render (fast, no file write)
//            _ = buildPDF(for: .sample)
//        }
//    }
    
    private static func buildPDF(for invoice: Invoice, user: UserModel) -> Data {
        let pageWidth: CGFloat = 612
        let pageHeight: CGFloat = 792
        let pageMargin: CGFloat = 50

        let pageBounds = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageBounds)

        return renderer.pdfData { context in
            var currentY: CGFloat = 0
            var pageNumber = 0

            func beginFirstPage() {
                pageNumber += 1
                context.beginPage()
                currentY = pageMargin

                // CHANGED: first page uses full header
                currentY = drawFirstPageHeader(
                    user: user,
                    pageWidth: pageWidth,
                    margin: pageMargin,
                    startY: currentY
                )
                currentY += 18

                currentY = drawBilling(
                    invoice: invoice,
                    paymentInstruction: "Accounts Payable",
                    pageWidth: pageWidth,
                    margin: pageMargin,
                    startY: currentY
                )
                currentY += 18
            }

            func beginOtherPage() {
                pageNumber += 1
                context.beginPage()
                currentY = pageMargin

                // CHANGED: next pages use compact repeated header
                currentY = drawOtherPageHeader(
                    invoice: invoice,
                    user: user,
                    pageNumber: pageNumber,
                    pageWidth: pageWidth,
                    margin: pageMargin,
                    startY: currentY
                )
                currentY += 18
            }

            beginFirstPage()

            for lineItem in invoice.lineItems {
                if currentY > pageHeight - 180 {
                    beginOtherPage()
                }

                currentY = drawWorkDay(
                    lineItem,
                    pageWidth: pageWidth,
                    margin: pageMargin,
                    startY: currentY
                )
                currentY += 12
            }

            if currentY > pageHeight - 180 {
                beginOtherPage()
            }

            currentY = drawTotals(
                for: invoice,
                pageWidth: pageWidth,
                margin: pageMargin,
                startY: currentY
            )
            currentY += 20

            if !invoice.paymentInstructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if currentY > pageHeight - 120 {
                    beginOtherPage()
                }

                currentY = drawPaymentInstructions(
                    for: invoice,
                    pageWidth: pageWidth,
                    margin: pageMargin,
                    startY: currentY
                )
            }

            drawFooter(
                for: invoice,
                pageWidth: pageWidth,
                pageHeight: pageHeight,
                margin: pageMargin
            )
        }
    }
    
    private static func drawFirstPageHeader(user: UserModel,
                                            pageWidth: CGFloat,
                                            margin: CGFloat,
                                            startY: CGFloat) -> CGFloat {
        let x = margin
        var y = startY

        let businessFont = UIFont.boldSystemFont(ofSize: 22)
        let nameFont = UIFont.systemFont(ofSize: 14, weight: .medium)
        let emailFont = UIFont.systemFont(ofSize: 14, weight: .regular)

        let businessName = (user.businessName ?? user.fullName)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        var nameLine = user.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let professionalTitle = user.professionalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !professionalTitle.isEmpty {
            nameLine += ", \(professionalTitle)"
        }

        let emailText = (user.businessEmail ?? user.email)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        

        // CHANGED: all lines use the exact same x so they align visually
        drawText(
            businessName,
            at: CGPoint(x: x, y: y),
            font: businessFont,
            color: .appBlack
        )

        // CHANGED: move y based on actual text height, not a guessed number
        y += (businessName as NSString).size(withAttributes: [.font: businessFont]).height + 10

        if !nameLine.isEmpty {
            drawText(
                nameLine,
                at: CGPoint(x: x, y: y),
                font: nameFont,
                color: .appBlack
            )
            y += (nameLine as NSString).size(withAttributes: [.font: nameFont]).height + 6
        }

        if !emailText.isEmpty {
            drawText(
                emailText,
                at: CGPoint(x: x, y: y),
                font: emailFont,
                color: .appBlack
            )
            y += (emailText as NSString).size(withAttributes: [.font: emailFont]).height + 8
        }

        drawHorizontalLine(
            from: CGPoint(x: margin, y: y),
            to: CGPoint(x: pageWidth - margin, y: y)
        )

        return y + 10
    }
    
    private static func drawOtherPageHeader(invoice: Invoice,
                                            user: UserModel,
                                            pageNumber: Int,
                                            pageWidth: CGFloat,
                                            margin: CGFloat,
                                            startY: CGFloat) -> CGFloat {
        var y = startY

        // CHANGED: business name on left
        drawText(
            user.businessName ?? user.fullName,
            at: CGPoint(x: margin, y: y),
            font: .boldSystemFont(ofSize: 16),
            color: UIColor.appBlack
        )

        // CHANGED: page number on right
        let pageText = "Page \(pageNumber)"
        let pageTextSize = (pageText as NSString).size(withAttributes: [
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ])

        drawText(
            pageText,
            at: CGPoint(x: pageWidth - margin - pageTextSize.width, y: y + 1),
            font: .systemFont(ofSize: 11, weight: .medium),
            color: .appBlack
        )

        y += 24

        drawHorizontalLine(
            from: CGPoint(x: margin, y: y),
            to: CGPoint(x: pageWidth - margin, y: y)
        )
        y += 14

        // CHANGED: invoice number under the divider
        drawText(
            "Invoice #: \(invoice.invoiceNumber)",
            at: CGPoint(x: margin, y: y),
            font: .systemFont(ofSize: 11),
            color: .darkGray
        )

        return y + 10
    }
    

    // MARK: - Header

    private static func drawHeader(for invoice: Invoice,
                                   user: UserModel,
                                   pageWidth: CGFloat,
                                   margin: CGFloat,
                                   startY: CGFloat) -> CGFloat {
        var y = startY
        
        drawText(
            user.businessName ?? user.fullName,
            at: CGPoint(x: margin, y: y),
            font: .boldSystemFont(ofSize: 20),
            color: UIColor.appBlack
        )
        
        y += 24
        
        if user.businessName != nil {
            drawText(
                "\(user.fullName)",
                at: CGPoint(x: margin, y: y),
                font: .systemFont(ofSize: 11),
                color: .textGray
            )
        }
        
        y += 14
        
        if let addressLine1 = user.addressLine1 {
            drawText(
                addressLine1,
                at: CGPoint(x: margin, y: y),
                font: .systemFont(ofSize: 11),
                color: .darkGray
            )
            y += 14
        }
        
        if let addressLine2 = user.addressLine2 {
            drawText(
                addressLine2,
                at: CGPoint(x: margin, y: y),
                font: .systemFont(ofSize: 11),
                color: .darkGray
            )
            y += 14
        }

        let contactLine = buildContactLine(phone: user.zipCode, email: user.businessEmail ?? user.email)
        if !contactLine.isEmpty {
            drawText(contactLine,
                     at: CGPoint(x: margin, y: y),
                     font: .systemFont(ofSize: 11),
                     color: .darkGray)
            y += 14
        }

        y += 4
        drawHorizontalLine(from: CGPoint(x: margin, y: y),
                           to: CGPoint(x: pageWidth - margin, y: y))
        return y + 10
    }

    private static func buildContactLine(phone: String?, email: String?) -> String {
        var parts: [String] = []
        if let phone, !phone.isEmpty { parts.append("Phone: \(phone)") }
        if let email, !email.isEmpty { parts.append("Email: \(email)") }
        return parts.joined(separator: "   ")
    }

    // MARK: - Billing Block

    private static func drawBilling(invoice: Invoice,
                                    paymentInstruction: String,
                                    pageWidth: CGFloat,
                                    margin: CGFloat,
                                    startY: CGFloat) -> CGFloat {

        var leftY = startY
        var rightY = startY

        let rightColumnX = pageWidth / 2 + 10
        
        // Left Column
        drawText(
            "Billed To",
            at: CGPoint(x: margin, y: leftY),
            font: .boldSystemFont(ofSize: 11)
        )
        leftY += 14
        if let client = invoice.subClient {
            drawText(
                client.name,
                at: CGPoint(x: margin, y: leftY),
                font: .systemFont(ofSize: 11)
            )
            leftY += 14
            
//            drawText(
//                "Accounts Payable",
//                at: CGPoint(x: margin, y: leftY),
//                font: .systemFont(ofSize: 11)
//            )
//            leftY += 14
            
            
            //        for addressLine in invoice.billedToAddress.lines {
            //            drawText(addressLine,
            //                     at: CGPoint(x: margin, y: leftY),
            //                     font: .systemFont(ofSize: 11),
            //                     color: .darkGray)
            //            leftY += 14
            //        }
            if let contactPerson = client.contactPerson {
                drawText(
                    contactPerson,
                    at: CGPoint(x: margin, y: leftY),
                    font: .systemFont(ofSize: 11)
                )
                leftY += 14
            }
            if let phone = client.phone {
                drawText(
                    phone,
                    at: CGPoint(x: margin, y: leftY),
                    font: .systemFont(ofSize: 11)
                )
                leftY += 14
            }
            if let email = client.email {
                drawText(
                    email,
                    at: CGPoint(x: margin, y: leftY),
                    font: .systemFont(ofSize: 11)
                )
                leftY += 14
            }
        }

//        if let billedToEmail = invoice.billedToEmail, !billedToEmail.isEmpty {
//            drawText(billedToEmail,
//                     at: CGPoint(x: margin, y: leftY),
//                     font: .systemFont(ofSize: 11),
//                     color: .darkGray)
//            leftY += 14
//        }

        // Right column
        drawText(
            "Invoice",
            at: CGPoint(x: rightColumnX, y: rightY),
            font: .boldSystemFont(ofSize: 11)
        )

        rightY += 14
        
        drawText("Invoice #: \(invoice.invoiceNumber)",
                 at: CGPoint(x: rightColumnX, y: rightY),
                 font: .systemFont(ofSize: 11),
                 color: .darkGray)
        rightY += 14

        for (label, value) in [
            ("Invoice Date:", invoice.issueDate.shortDate()),
            ("Due Date:", invoice.dueDate.shortDate()),
//            ("Terms:", invoice.terms)
        ] {
            drawText("\(label) \(value)",
                     at: CGPoint(x: rightColumnX, y: rightY),
                     font: .systemFont(ofSize: 11),
                     color: .darkGray)
            rightY += 14
        }

        return max(leftY, rightY) + 4
    }

    // MARK: - Work Day + Table

    private static func drawWorkDay(_ lineItem: InvoiceLineItem,
                                    pageWidth: CGFloat,
                                    margin: CGFloat,
                                    startY: CGFloat) -> CGFloat {
        var y = startY
        
        let trimmedLocation = lineItem.location?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
         
         let titleText: String
         if trimmedLocation.isEmpty {
             titleText = "\(lineItem.dateOfService.shortDate()) — \(lineItem.workType.rawValue)"
         } else {
             titleText = "\(lineItem.dateOfService.shortDate()) — \(lineItem.workType.rawValue), \(trimmedLocation)"
         }
//        drawText("\(lineItem.dateOfService.shortDate()) — \(lineItem.workType.rawValue)",
//                 at: CGPoint(x: margin, y: y),
//                 font: .boldSystemFont(ofSize: 12))
        drawText(
            titleText,
            at: CGPoint(x: margin, y: y),
            font: .boldSystemFont(ofSize: 12)
        )
        y += 16

        y += 4
        y = drawTableHeader(pageWidth: pageWidth, margin: margin, startY: y)
        y = drawTableRow(
            lineItem.description,
            quantity: Double(lineItem.quantity),
            rate: lineItem.rate,
            amount: lineItem.amount,
            pageWidth: pageWidth,
            margin: margin,
            startY: y
        )
        
        let mileage = lineItem.mileage
        if mileage.miles != 0 && mileage.ratePerMile != 0 {
            y = drawTableRow(
                "Mileage",
                quantity: mileage.miles,
                rate: mileage.ratePerMile,
                amount: mileage.amount,
                pageWidth: pageWidth,
                margin: margin,
                startY: y
            )
        }
        
        if let perDiem = lineItem.perDiem {
            y = drawTableRow(
                "Per Diem",
                quantity: Double(perDiem.days),
                rate: perDiem.ratePerDay,
                amount: perDiem.amount,
                pageWidth: pageWidth,
                margin: margin,
                startY: y
            )
        }
        
        if lineItem.bonusPayment > 0 {
            y = drawTableRow(
                "Bonus",
                quantity: 1,
                rate: 0,
                amount: lineItem.bonusPayment,
                pageWidth: pageWidth,
                margin: margin,
                startY: y
            )
        }
        //y = drawTableRow(lineItem, pageWidth: pageWidth, margin: margin, startY: y)

//        for item in workDay.lineItems {
//            y = drawTableRow(item, pageWidth: pageWidth, margin: margin, startY: y)
//        }

        return y
    }

    private static func drawTableHeader(pageWidth: CGFloat, margin: CGFloat, startY: CGFloat) -> CGFloat {
        UIColor(white: 0.93, alpha: 1).setFill()
        UIBezierPath(rect: CGRect(x: margin, y: startY, width: pageWidth - margin * 2, height: 20)).fill()

        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 10)
        ]

        let columns = tableColumnPositions(pageWidth: pageWidth, margin: margin)

        NSAttributedString(string: "Description", attributes: headerAttributes).draw(at: CGPoint(x: columns.descriptionX, y: startY + 5))
        NSAttributedString(string: "Qty", attributes: headerAttributes).draw(at: CGPoint(x: columns.qtyX, y: startY + 5))
        NSAttributedString(string: "Rate", attributes: headerAttributes).draw(at: CGPoint(x: columns.rateX, y: startY + 5))
        NSAttributedString(string: "Amount", attributes: headerAttributes).draw(at: CGPoint(x: columns.amountX, y: startY + 5))

        return startY + 22
    }

    private static func drawTableRow(_ description: String,
                                     quantity: Double,
                                     rate: Double,
                                     amount: Double,
                                     pageWidth: CGFloat,
                                     margin: CGFloat,
                                     startY: CGFloat) -> CGFloat {

        let rowAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: UIColor.black
        ]

        let columns = tableColumnPositions(pageWidth: pageWidth, margin: margin)

        NSAttributedString(string: description, attributes: rowAttributes).draw(at: CGPoint(x: columns.descriptionX, y: startY + 3))
        NSAttributedString(string: String(quantity), attributes: rowAttributes).draw(at: CGPoint(x: columns.qtyX, y: startY + 3))
        NSAttributedString(string: rate.asCurrency(), attributes: rowAttributes).draw(at: CGPoint(x: columns.rateX, y: startY + 3))
        NSAttributedString(string: amount.asCurrency(), attributes: rowAttributes).draw(at: CGPoint(x: columns.amountX, y: startY + 3))

        drawHorizontalLine(from: CGPoint(x: margin, y: startY + 18),
                           to: CGPoint(x: pageWidth - margin, y: startY + 18),
                           color: UIColor(white: 0.88, alpha: 1),
                           lineWidth: 0.4)

        return startY + 18
    }

    private struct TableColumns {
        let descriptionX: CGFloat
        let qtyX: CGFloat
        let rateX: CGFloat
        let amountX: CGFloat
    }

    private static func tableColumnPositions(pageWidth: CGFloat, margin: CGFloat) -> TableColumns {
        TableColumns(
            descriptionX: margin + 4,
            qtyX: pageWidth - margin - 220,
            rateX: pageWidth - margin - 150,
            amountX: pageWidth - margin - 68
        )
    }

    // MARK: - Totals

    private static func drawTotals(for invoice: Invoice,
                                   pageWidth: CGFloat,
                                   margin: CGFloat,
                                   startY: CGFloat) -> CGFloat {
        var y = startY

        let tableX = margin
        let tableWidth = pageWidth - (margin * 2)
        let headerHeight: CGFloat = 20
        
        let columns = tableColumnPositions(pageWidth: pageWidth, margin: margin)
        
        let mileageReimbursement = invoice.mileageSubtotal + invoice.perDiemSubtotal + invoice.bonusSubtotal
        
        let subtotal = invoice.lineItemsSubtotal
        
        let total = subtotal + mileageReimbursement
        
        drawHorizontalLine(
            from: CGPoint(x: tableX, y: y - 6),
            to: CGPoint(x: tableX + tableWidth, y: y - 6),
            color: UIColor(white: 0.68, alpha: 1),   // CHANGED: darker for better contrast
            lineWidth: 1.0      
        )

        UIColor(white: 0.93, alpha: 1).setFill()
        UIBezierPath(rect: CGRect(x: tableX, y: y, width: tableWidth, height: headerHeight)).fill()

        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 10),
            .foregroundColor: UIColor.black
        ]

        let rowAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: UIColor.black
        ]

//        let boldRowAttributes: [NSAttributedString.Key: Any] = [
//            .font: UIFont.boldSystemFont(ofSize: 10),
//            .foregroundColor: UIColor.black
//        ]
        
        let emphasisRowAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 10),
            .foregroundColor: UIColor.black
        ]

        // CHANGED: total due stands out more
        let totalDueAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 12),
            .foregroundColor: UIColor.black
        ]

        NSAttributedString(string: "Totals", attributes: headerAttributes)
            .draw(at: CGPoint(x: columns.descriptionX, y: y + 5))

        NSAttributedString(string: "Amount", attributes: headerAttributes)
            .draw(at: CGPoint(x: columns.amountX, y: y + 5))

        y += headerHeight

        func drawRow(
            _ title: String,
            _ value: Double,
            attributes: [NSAttributedString.Key: Any],
            lineColor: UIColor = UIColor(white: 0.88, alpha: 1),
            rowHeight: CGFloat = 18
        ) {
//            let attrs = bold ? boldRowAttributes : rowAttributes

            NSAttributedString(string: title, attributes: attributes)
                .draw(at: CGPoint(x: columns.descriptionX, y: y + 4))

            NSAttributedString(string: value.asCurrency(), attributes: attributes)
                .draw(at: CGPoint(x: columns.amountX, y: y + 4))

            drawHorizontalLine(
                from: CGPoint(x: tableX, y: y + rowHeight),
                to: CGPoint(x: tableX + tableWidth, y: y + rowHeight),
                color: UIColor(white: 0.88, alpha: 1),
                lineWidth: 0.4
            )

            y += rowHeight
        }
        
        drawRow("Mileage Reimbursement", mileageReimbursement, attributes: rowAttributes)
        drawRow("Subtotal", subtotal, attributes: emphasisRowAttributes)
        
        drawHorizontalLine(
            from: CGPoint(x: tableX, y: y),
            to: CGPoint(x: tableX + tableWidth, y: y),
            color: UIColor(white: 0.78, alpha: 1),
            lineWidth: 0.8
        )

        // CHANGED: larger, bold Total Due
        drawRow("Total Due", total, attributes: totalDueAttributes, lineColor: UIColor(white: 0.82, alpha: 1), rowHeight: 20)

        return y
    }

    // MARK: - Payment Instructions

    private static func drawPaymentInstructions(for invoice: Invoice,
                                                pageWidth: CGFloat,
                                                margin: CGFloat,
                                                startY: CGFloat) -> CGFloat {
        var y = startY

        drawText("Payment Instructions",
                 at: CGPoint(x: margin, y: y),
                 font: .boldSystemFont(ofSize: 11))
        y += 16

        let paragraphAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11),
            .foregroundColor: UIColor.black
        ]

        (invoice.paymentInstructions as NSString).draw(
            in: CGRect(x: margin, y: y, width: pageWidth - margin * 2, height: 40),
            withAttributes: paragraphAttributes
        )

        return y + 32
    }

    // MARK: - Footer

    private static func drawFooter(for invoice: Invoice,
                                   pageWidth: CGFloat,
                                   pageHeight: CGFloat,
                                   margin: CGFloat) {
        let footerY = pageHeight - margin - 28

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center

        let footerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9),
            .foregroundColor: UIColor.gray,
            .paragraphStyle: paragraphStyle
        ]

        ("Generated with MedTrax Solutions" as NSString).draw(
            in: CGRect(x: margin, y: footerY, width: pageWidth - margin * 2, height: 14),
            withAttributes: footerAttributes
        )

        (invoice.footerNote as NSString).draw(
            in: CGRect(x: margin, y: footerY + 13, width: pageWidth - margin * 2, height: 14),
            withAttributes: footerAttributes
        )
    }

    // MARK: - Low-level drawing helpers

    private static func drawText(_ text: String,
                                 at point: CGPoint,
                                 font: UIFont,
                                 color: UIColor = .black) {
        let attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color
            ]
        )
        attributedText.draw(at: point)
    }

    private static func drawHorizontalLine(from start: CGPoint,
                                           to end: CGPoint,
                                           color: UIColor = .lightGray,
                                           lineWidth: CGFloat = 0.5) {
        let path = UIBezierPath()
        path.move(to: start)
        path.addLine(to: end)

        color.setStroke()
        path.lineWidth = lineWidth
        path.stroke()
    }
}

private enum PDFLayout {
    static let pageMargin: CGFloat = 48

    static let providerNameFont: CGFloat = 20
    static let sectionTitleFont: CGFloat = 12
    static let bodyFont: CGFloat = 10
    static let smallFont: CGFloat = 9

    static let headerBottomGap: CGFloat = 14
    static let billingBottomGap: CGFloat = 20
    static let sectionBottomGap: CGFloat = 10

    static let lineHeightBody: CGFloat = 14
    static let lineHeightCompact: CGFloat = 12

    static let tableHeaderHeight: CGFloat = 20
    static let tableRowHeight: CGFloat = 18

    static let footerFont: CGFloat = 9
}
