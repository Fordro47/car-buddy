import SwiftUI

enum AppTheme {
    static let cardCornerRadius: CGFloat = 18
    static let fieldCornerRadius: CGFloat = 12
    static let sectionSpacing: CGFloat = 22
    static let horizontalPadding: CGFloat = 20
    static let cardPadding: CGFloat = 18
}

extension Color {
    static let themeBackground = Color("ThemeBackground")
    static let themeCard = Color("ThemeCard")
    static let themeField = Color("ThemeField")
    static let themeTextPrimary = Color("ThemeTextPrimary")
    static let themeTextSecondary = Color("ThemeTextSecondary")
    static let themeDanger = Color("ThemeDanger")
    static let themeCaution = Color("ThemeCaution")
}
