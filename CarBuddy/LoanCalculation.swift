import Foundation

/// Purchase inputs for estimating total financing cost.
/// - Note: Sales tax is modeled on `(purchasePrice - tradeInValue)` for the vehicle portion,
///   which matches many US states; local rules vary—users should verify for their state.
struct LoanInputs: Equatable, Sendable {
    var purchasePrice: Decimal
    var downPayment: Decimal
    var tradeInValue: Decimal
    /// Whole percent, e.g. `7.25` for 7.25%.
    var salesTaxRatePercent: Decimal
    var documentationFees: Decimal
    var registrationFees: Decimal
    var otherAddOns: Decimal
    /// Annual percent, e.g. `6.99` for 6.99% APR.
    var annualPercentRate: Decimal
    var termMonths: Int

    static let zero = LoanInputs(
        purchasePrice: 0,
        downPayment: 0,
        tradeInValue: 0,
        salesTaxRatePercent: 0,
        documentationFees: 0,
        registrationFees: 0,
        otherAddOns: 0,
        annualPercentRate: 0,
        termMonths: 0
    )
}

enum LoanCalculationError: Error, Equatable, Sendable {
    case invalidTerm
    case negativeValues
}

struct LoanOutputs: Equatable, Sendable {
    /// Tax on the vehicle after trade-in credit (see `LoanInputs` note).
    var salesTaxAmount: Decimal
    /// Total amount owed before applying down payment (price + fees + tax − trade-in).
    var totalBeforeFinancing: Decimal
    /// Principal financed (cannot be negative).
    var amountFinanced: Decimal
    var monthlyPayment: Decimal
    /// Sum of scheduled loan payments (`monthlyPayment × term`), excluding down payment.
    var totalLoanPayments: Decimal
    var totalInterest: Decimal
    /// Down payment only (upfront cash counted in this MVP).
    var upfrontCash: Decimal
    /// Down payment plus all loan payments.
    var totalCostToBuyer: Decimal
}

enum LoanCalculation {
    static func calculate(_ inputs: LoanInputs) throws -> LoanOutputs {
        guard inputs.termMonths > 0 else { throw LoanCalculationError.invalidTerm }

        let nonNegativeKeys: [(String, Decimal)] = [
            ("Purchase price", inputs.purchasePrice),
            ("Down payment", inputs.downPayment),
            ("Trade-in value", inputs.tradeInValue),
            ("Sales tax rate", inputs.salesTaxRatePercent),
            ("Documentation fees", inputs.documentationFees),
            ("Registration fees", inputs.registrationFees),
            ("Other add-ons", inputs.otherAddOns),
            ("Interest rate", inputs.annualPercentRate)
        ]

        if nonNegativeKeys.contains(where: { $0.1 < 0 }) {
            throw LoanCalculationError.negativeValues
        }

        let taxableVehicleBase = max(0, inputs.purchasePrice - inputs.tradeInValue)
        let salesTaxAmount = (taxableVehicleBase * (inputs.salesTaxRatePercent / 100)).roundedCurrency(scale: 2)

        let totalBeforeFinancing =
            inputs.purchasePrice
            + inputs.documentationFees
            + inputs.registrationFees
            + inputs.otherAddOns
            + salesTaxAmount
            - inputs.tradeInValue

        let roundedTotalBefore = totalBeforeFinancing.roundedCurrency(scale: 2)
        let roundedDown = inputs.downPayment.roundedCurrency(scale: 2)

        let amountFinanced = max(0, roundedTotalBefore - roundedDown).roundedCurrency(scale: 2)

        let monthlyPayment = monthlyPaymentAmount(
            principal: amountFinanced,
            annualPercentRate: inputs.annualPercentRate,
            months: inputs.termMonths
        )

        let totalLoanPayments = (monthlyPayment * Decimal(inputs.termMonths)).roundedCurrency(scale: 2)
        let totalInterest = max(0, totalLoanPayments - amountFinanced).roundedCurrency(scale: 2)

        let roundedMonthly = monthlyPayment.roundedCurrency(scale: 2)
        let adjustedTotalLoanPayments = (roundedMonthly * Decimal(inputs.termMonths)).roundedCurrency(scale: 2)
        let adjustedTotalInterest = max(0, adjustedTotalLoanPayments - amountFinanced).roundedCurrency(scale: 2)

        let totalCostToBuyer = (roundedDown + adjustedTotalLoanPayments).roundedCurrency(scale: 2)

        return LoanOutputs(
            salesTaxAmount: salesTaxAmount,
            totalBeforeFinancing: roundedTotalBefore,
            amountFinanced: amountFinanced,
            monthlyPayment: roundedMonthly,
            totalLoanPayments: adjustedTotalLoanPayments,
            totalInterest: adjustedTotalInterest,
            upfrontCash: roundedDown,
            totalCostToBuyer: totalCostToBuyer
        )
    }

    /// Standard fixed-rate amortized payment. Returns 0 if principal is 0.
    static func monthlyPaymentAmount(principal: Decimal, annualPercentRate: Decimal, months: Int) -> Decimal {
        guard principal > 0, months > 0 else { return 0 }

        if annualPercentRate == 0 {
            return (principal / Decimal(months)).roundedCurrency(scale: 2)
        }

        let principalDouble = Double(truncating: principal as NSDecimalNumber)
        let monthlyRate = Double(truncating: annualPercentRate as NSDecimalNumber) / 12 / 100
        let count = Double(months)
        let factor = pow(1 + monthlyRate, count)
        let payment = principalDouble * (monthlyRate * factor) / (factor - 1)

        guard payment.isFinite else { return 0 }
        return Decimal(string: String(format: "%.2f", payment), locale: Locale(identifier: "en_US_POSIX")) ?? 0
    }
}

extension Decimal {
    func roundedCurrency(scale: Int) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, .plain)
        return result
    }
}
