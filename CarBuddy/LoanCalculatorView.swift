import SwiftUI

struct LoanCalculatorView: View {
    @State private var viewModel = LoanCalculatorViewModel()

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ZStack {
            Color.themeBackground.ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color.themeCard.opacity(0.55),
                    Color.themeBackground,
                ],
                startPoint: .topLeading,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
                    introBlock

                    sectionCard(title: "Vehicle & fees") {
                        currencyField(
                            title: "Purchase price",
                            placeholder: "0.00",
                            text: $viewModel.purchasePriceText,
                            hint: "Price before tax, often on the buyer’s order."
                        )
                        currencyField(
                            title: "Down payment",
                            placeholder: "0",
                            text: $viewModel.downPaymentText,
                            hint: "Cash you pay at signing toward the deal."
                        )
                        currencyField(
                            title: "Trade-in value",
                            placeholder: "0",
                            text: $viewModel.tradeInText,
                            hint: "Credit applied from your current vehicle."
                        )
                        percentField(
                            title: "Sales tax rate",
                            placeholder: "7.25%",
                            text: $viewModel.salesTaxRateText,
                            hint: "Many states tax after the trade-in credit—confirm your state’s rules."
                        )
                        currencyField(
                            title: "Documentation fees",
                            placeholder: "0",
                            text: $viewModel.documentationFeesText,
                            hint: "Dealer doc or processing fees."
                        )
                        currencyField(
                            title: "Registration & title",
                            placeholder: "0",
                            text: $viewModel.registrationFeesText,
                            hint: "DMV registration, title, and plate costs."
                        )
                        currencyField(
                            title: "Other add-ons",
                            placeholder: "0",
                            text: $viewModel.otherAddOnsText,
                            hint: "Warranties and extras—often rolled into the loan."
                        )
                    }

                    sectionCard(title: "Financing") {
                        percentField(
                            title: "APR",
                            placeholder: "6.9%",
                            text: $viewModel.annualPercentRateText,
                            hint: "Compare with your bank or credit union, not only the dealer."
                        )
                        inputField(title: "Loan length") {
                            TextField("60", text: $viewModel.termMonthsText)
                                .keyboardType(.numberPad)
                                .accessibilityLabel("Loan length in months")
                        }
                        Text("Shorter terms: higher payment, usually less interest overall.")
                            .font(.caption)
                            .foregroundStyle(Color.themeTextSecondary)
                    }

                    actionButtons(viewModel: viewModel)

                    if let message = viewModel.validationMessage {
                        validationBanner(message)
                    }

                    if let outputs = viewModel.outputs, let inputs = viewModel.lastInputs {
                        resultsSection(outputs: outputs, inputs: inputs)
                    }
                }
                .padding(.horizontal, AppTheme.horizontalPadding)
                .padding(.bottom, 36)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationTitle("Car Buddy")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color.themeBackground.opacity(0.92), for: .navigationBar)
        .tint(Color.accentColor)
    }

    private var introBlock: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "car.side.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)

            Text(
                "See the full cost of the car—not just the monthly payment. Everything stays on your device."
            )
            .font(.subheadline)
            .foregroundStyle(Color.themeTextSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(
                "Car Buddy explains the full cost of financing. All calculations happen on your device."
            )
        }
        .padding(AppTheme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    private func sectionCard<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.themeTextSecondary)
                .textCase(.uppercase)
                .tracking(0.8)

            VStack(alignment: .leading, spacing: 16) {
                content()
            }
        }
        .padding(AppTheme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
            .fill(Color.themeCard)
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            }
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.fieldCornerRadius, style: .continuous)
            .fill(Color.themeField)
            .overlay {
                RoundedRectangle(cornerRadius: AppTheme.fieldCornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
            }
    }

    private func currencyField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        hint: String
    ) -> some View {
        inputField(title: title) {
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .accessibilityLabel(title)
        } hint: {
            Text(hint)
                .font(.caption)
                .foregroundStyle(Color.themeTextSecondary)
        }
    }

    private func percentField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        hint: String
    ) -> some View {
        inputField(title: title) {
            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .accessibilityLabel(title)
        } hint: {
            Text(hint)
                .font(.caption)
                .foregroundStyle(Color.themeTextSecondary)
        }
    }

    private func inputField<Content: View, Hint: View>(
        title: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder hint: () -> Hint
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.themeTextPrimary)

            content()
                .font(.body)
                .foregroundStyle(Color.themeTextPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(fieldBackground)

            hint()
        }
    }

    private func inputField<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        inputField(title: title, content: content, hint: { EmptyView() })
    }

    private func actionButtons(viewModel: LoanCalculatorViewModel) -> some View {
        VStack(spacing: 12) {
            Button {
                viewModel.calculate()
            } label: {
                Text("Calculate totals")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Button {
                viewModel.reset()
            } label: {
                Text("Clear inputs")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
        }
        .accessibilityElement(children: .contain)
    }

    private func validationBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "xmark.circle.fill")
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.themeDanger)
                .accessibilityHidden(true)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.themeDanger)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppTheme.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .fill(Color.themeDanger.opacity(0.14))
                .overlay {
                    RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                        .strokeBorder(Color.themeDanger.opacity(0.35), lineWidth: 1)
                }
        }
        .accessibilityLabel("Error. \(message)")
    }

    private func resultsSection(outputs: LoanOutputs, inputs: LoanInputs) -> some View {
        let snapshot = LoanInputsSnapshot(from: inputs)
        let warnings = viewModel.warnings(for: outputs, inputs: snapshot)

        return VStack(alignment: .leading, spacing: AppTheme.sectionSpacing) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your numbers")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themeTextSecondary)
                    .textCase(.uppercase)
                    .tracking(0.8)

                Text("Estimated monthly payment")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.themeTextSecondary)

                Text(outputs.monthlyPayment, format: .currency(code: currencyCode))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.themeTextPrimary)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(
                        "Estimated monthly payment \(outputs.monthlyPayment.formatted(.currency(code: currencyCode)))"
                    )

                Text(outputs.totalCostToBuyer, format: .currency(code: currencyCode))
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color.accentColor)
                    .accessibilityLabel(
                        "Total cost including down payment and all payments \(outputs.totalCostToBuyer.formatted(.currency(code: currencyCode)))"
                    )

                Text("Total you’ll pay (down payment + all monthly payments)")
                    .font(.caption)
                    .foregroundStyle(Color.themeTextSecondary)
            }
            .padding(AppTheme.cardPadding + 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius + 2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.themeField,
                                Color.themeCard,
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius + 2, style: .continuous)
                            .strokeBorder(Color.accentColor.opacity(0.4), lineWidth: 1.5)
                    }
            }

            sectionCard(title: "Breakdown") {
                VStack(spacing: 0) {
                    resultLine("Amount financed", outputs.amountFinanced)
                    Divider().background(Color.white.opacity(0.12))
                    resultLine("Sales tax (estimate)", outputs.salesTaxAmount)
                    Divider().background(Color.white.opacity(0.12))
                    resultLine("Total before financing", outputs.totalBeforeFinancing)
                    Divider().background(Color.white.opacity(0.12))
                    resultLine("Total interest", outputs.totalInterest)
                    Divider().background(Color.white.opacity(0.12))
                    resultLine("Total loan payments", outputs.totalLoanPayments)
                    Divider().background(Color.white.opacity(0.12))
                    resultLine("Upfront (down payment)", outputs.upfrontCash)
                }
            }

            if !warnings.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Double-check")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.themeTextSecondary)
                        .textCase(.uppercase)
                        .tracking(0.8)

                    ForEach(Array(warnings.enumerated()), id: \.offset) { _, warning in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Color.themeCaution)
                                .accessibilityHidden(true)

                            Text(warning)
                                .font(.footnote)
                                .foregroundStyle(Color.themeTextPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityLabel(warning)
                    }
                }
                .padding(AppTheme.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(cardBackground)
            }

            sectionCard(title: "Why this matters") {
                Text(
                    "Dealers often highlight a low monthly payment. That can mask a longer loan or a higher APR—so you pay more over time. Compare total cost, APR, and term before you sign."
                )
                .font(.footnote)
                .foregroundStyle(Color.themeTextSecondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func resultLine(_ title: String, _ value: Decimal) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Color.themeTextSecondary)
            Spacer(minLength: 12)
            Text(value, format: .currency(code: currencyCode))
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Color.themeTextPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .accessibilityLabel("\(title) \(value.formatted(.currency(code: currencyCode)))")
    }
}

#Preview("Calculator") {
    NavigationStack {
        LoanCalculatorView()
    }
    .preferredColorScheme(.dark)
}
