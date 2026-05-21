import XCTest
@testable import CarBuddy

final class LoanCalculationTests: XCTestCase {
    func testZeroInterestSplitsPrincipalEvenly() throws {
        let inputs = LoanInputs(
            purchasePrice: 10_000,
            downPayment: 0,
            tradeInValue: 0,
            salesTaxRatePercent: 0,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 0,
            termMonths: 50
        )

        let result = try LoanCalculation.calculate(inputs)
        XCTAssertEqual(result.amountFinanced, 10_000)
        XCTAssertEqual(result.monthlyPayment, 200)
        XCTAssertEqual(result.totalInterest, 0)
        XCTAssertEqual(result.totalLoanPayments, 10_000)
    }

    func testSalesTaxUsesTradeInCreditAgainstVehiclePrice() throws {
        let withTradeIn = LoanInputs(
            purchasePrice: 30_000,
            downPayment: 0,
            tradeInValue: 5_000,
            salesTaxRatePercent: 10,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 0,
            termMonths: 12
        )

        let withoutTradeIn = LoanInputs(
            purchasePrice: 30_000,
            downPayment: 0,
            tradeInValue: 0,
            salesTaxRatePercent: 10,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 0,
            termMonths: 12
        )

        let tradeResult = try LoanCalculation.calculate(withTradeIn)
        let noTradeResult = try LoanCalculation.calculate(withoutTradeIn)

        XCTAssertEqual(tradeResult.salesTaxAmount, 2_500)
        XCTAssertEqual(noTradeResult.salesTaxAmount, 3_000)
    }

    func testAmountFinancedIncludesFeesAndTaxes() throws {
        let inputs = LoanInputs(
            purchasePrice: 20_000,
            downPayment: 1_000,
            tradeInValue: 0,
            salesTaxRatePercent: 5,
            documentationFees: 500,
            registrationFees: 250,
            otherAddOns: 750,
            annualPercentRate: 0,
            termMonths: 60
        )

        let result = try LoanCalculation.calculate(inputs)
        XCTAssertEqual(result.salesTaxAmount, 1_000)
        XCTAssertEqual(result.totalBeforeFinancing, 22_500)
        XCTAssertEqual(result.amountFinanced, 21_500)
    }

    func testNegativeInputsThrow() {
        let invalid = LoanInputs(
            purchasePrice: -1,
            downPayment: 0,
            tradeInValue: 0,
            salesTaxRatePercent: 0,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 5,
            termMonths: 60
        )

        XCTAssertThrowsError(try LoanCalculation.calculate(invalid)) { error in
            XCTAssertEqual(error as? LoanCalculationError, .negativeValues)
        }
    }

    func testInvalidTermThrows() {
        let invalid = LoanInputs(
            purchasePrice: 20_000,
            downPayment: 0,
            tradeInValue: 0,
            salesTaxRatePercent: 0,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 5,
            termMonths: 0
        )

        XCTAssertThrowsError(try LoanCalculation.calculate(invalid)) { error in
            XCTAssertEqual(error as? LoanCalculationError, .invalidTerm)
        }
    }

    func testMonthlyPaymentMatchesKnownAmortization() throws {
        let principal = Decimal(string: "25000")!
        let payment = LoanCalculation.monthlyPaymentAmount(
            principal: principal,
            annualPercentRate: Decimal(string: "6")!,
            months: 60
        )

        XCTAssertEqual(payment, Decimal(string: "483.32")!)
    }

    func testOverpaymentDownReducesFinancedAmountToZero() throws {
        let inputs = LoanInputs(
            purchasePrice: 10_000,
            downPayment: 15_000,
            tradeInValue: 0,
            salesTaxRatePercent: 0,
            documentationFees: 0,
            registrationFees: 0,
            otherAddOns: 0,
            annualPercentRate: 7,
            termMonths: 48
        )

        let result = try LoanCalculation.calculate(inputs)
        XCTAssertEqual(result.amountFinanced, 0)
        XCTAssertEqual(result.monthlyPayment, 0)
        XCTAssertEqual(result.totalInterest, 0)
    }
}
