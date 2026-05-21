import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            LoanCalculatorView()
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
