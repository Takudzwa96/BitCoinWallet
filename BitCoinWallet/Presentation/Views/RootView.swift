import SwiftUI

/// Handles splash-to-main transition.
struct RootView: View {
    let viewModel: WalletViewModel
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                ContentView(viewModel: viewModel)
                    .accessibilityIdentifier("mainScreen")
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.8), value: showSplash)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                showSplash = false
            }
        }
    }
}

#Preview {
    RootView(
        viewModel: WalletViewModel(
            amountStore: BitcoinAmountStore(),
            useCase: GetPortfolioSnapshotUseCase(
                repository: FixerRatesRepository(
                    client: FixerAPIClient(apiKey: "preview")
                )
            )
        )
    )
}
