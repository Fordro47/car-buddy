import Observation
import SwiftUI

@Observable
final class LoanCalculatorViewModel {
    var purchasePriceText = ""
    var downPaymentText = ""
    var tradeInText = ""
    var salesTaxRateText = ""
    var documentationFeesText = ""
    var registrationFeesText = ""
    var otherAddOnsText = ""
    var annualPercentRateText = ""
    var termMonthsText = "60"

    var outputs: LoanOutputs?
    var lastInputs: LoanInputs?
    var validationMessage: String?

    private let currencyParser = DecimalInputParser.currency
    private let percentParser = DecimalInputParser.percent
    private let integerParser = IntegerInputParser()

    func reset() {
        purchasePriceText = ""
        downPaymentText = ""
        tradeInText = ""
        salesTaxRateText = ""
        documentationFeesText = ""
        registrationFeesText = ""
        otherAddOnsText = ""
        annualPercentRateText = ""
        termMonthsText = "60"
        outputs = nil
        lastInputs = nil
        validationMessage = nil
    }

    func calculate() {
        validationMessage = nil
        outputs = nil
        lastInputs = nil

        guard let purchasePrice = currencyParser.parse(purchasePriceText) else {
            validationMessage = "Enter a valid purchase price."
            return
        }
        let downPayment = currencyParser.parse(downPaymentText) ?? 0
        let tradeIn = currencyParser.parse(tradeInText) ?? 0
        let documentationFees = currencyParser.parse(documentationFeesText) ?? 0
        let registrationFees = currencyParser.parse(registrationFeesText) ?? 0
        let otherAddOns = currencyParser.parse(otherAddOnsText) ?? 0

        guard let salesTaxRatePercent = percentParser.parse(salesTaxRateText) else {
            validationMessage = "Enter a valid sales tax rate."
            return
        }

        guard let annualPercentRate = percentParser.parse(annualPercentRateText) else {
            validationMessage = "Enter a valid interest rate (APR)."
            return
        }

        guard let termMonths = integerParser.parse(termMonthsText), termMonths > 0 else {
            validationMessage = "Enter loan length in months (1–120)."
            return
        }

        guard termMonths <= 120 else {
            validationMessage = "Loan length seems too long. Enter months between 1 and 120."
            return
        }

        let inputs = LoanInputs(
            purchasePrice: purchasePrice,
            downPayment: downPayment,
            tradeInValue: tradeIn,
            salesTaxRatePercent: salesTaxRatePercent,
            documentationFees: documentationFees,
            registrationFees: registrationFees,
            otherAddOns: otherAddOns,
            annualPercentRate: annualPercentRate,
            termMonths: termMonths
        )

        do {
            outputs = try LoanCalculation.calculate(inputs)
            lastInputs = inputs
        } catch LoanCalculationError.invalidTerm {
            validationMessage = "Loan length must be at least one month."
        } catch LoanCalculationError.negativeValues {
            validationMessage = "All amounts must be zero or positive."
        } catch {
            validationMessage = "Something went wrong. Check your entries."
        }
    }

    /// Plain-language flags for common financing patterns.
    func warnings(for outputs: LoanOutputs, inputs: LoanInputsSnapshot) -> [String] {
        var messages: [String] = []

        if inputs.termMonths > 72 {
            messages.append("Long loans (over 72 months) often mean more total interest—even if the monthly payment looks small.")
        }

        if inputs.annualPercentRate > Decimal(10) {
            messages.append("APR above 10% is expensive. Compare offers from banks and credit unions before signing.")
        }

        if inputs.purchasePrice > 0 {
            let downRatio = inputs.downPayment / inputs.purchasePrice
            let tenPercent = Decimal(1) / Decimal(10)
            if downRatio < tenPercent && inputs.downPayment < inputs.purchasePrice {
                messages.append("A down payment under 10% of the price increases financed amount and interest.")
            }
        }

        if inputs.otherAddOns > Decimal(2_000) {
            messages.append("Large add-ons are often rolled into the loan—increasing interest. Confirm each charge before financing.")
        }

        if outputs.amountFinanced > 0, outputs.totalInterest > 0, outputs.totalLoanPayments > 0 {
            let interestRatio = Double(truncating: (outputs.totalInterest / outputs.totalLoanPayments) as NSDecimalNumber)
            if interestRatio > 0.20 {
                messages.append("A large share of your payments may go to interest. Shorter terms or lower APR reduce that share.")
            }
        }

        return messages
    }
}

struct LoanInputsSnapshot {
    var purchasePrice: Decimal
    var downPayment: Decimal
    var tradeInValue: Decimal
    var salesTaxRatePercent: Decimal
    var annualPercentRate: Decimal
    var termMonths: Int
    var otherAddOns: Decimal

    init(from inputs: LoanInputs) {
        self.purchasePrice = inputs.purchasePrice
        self.downPayment = inputs.downPayment
        self.tradeInValue = inputs.tradeInValue
        self.salesTaxRatePercent = inputs.salesTaxRatePercent
        self.annualPercentRate = inputs.annualPercentRate
        self.termMonths = inputs.termMonths
        self.otherAddOns = inputs.otherAddOns
    }
}

struct DecimalInputParser {
    static let currency = DecimalInputParser(allowsPercent: false)
    static let percent = DecimalInputParser(allowsPercent: true)

    private let allowsPercent: Bool

    init(allowsPercent: Bool) {
        self.allowsPercent = allowsPercent
    }

    func parse(_ text: String) -> Decimal? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var working = trimmed
        if allowsPercent, working.hasSuffix("%") {
            working.removeLast()
            working = working.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let normalized = working
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "$", with: "")

        guard !normalized.isEmpty else { return nil }
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}

private struct IntegerInputParser {
    func parse(_ text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed.replacingOccurrences(of: ",", with: "")
        return Int(normalized)
    }
}
