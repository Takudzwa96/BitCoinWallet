import SwiftUI

/// Launch splash screen with subtle animation.
struct SplashView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.orange.opacity(0.9), Color.pink.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 140, height: 140)
                        .scaleEffect(animate ? 1.0 : 0.85)
                        .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: animate)

                    Image(systemName: "bitcoinsign.circle.fill")
                        .font(.system(size: 72))
                        .foregroundColor(.white)
                        .shadow(radius: 12)
                        .scaleEffect(animate ? 1.0 : 0.9)
                        .animation(.easeInOut(duration: 1.0), value: animate)
                }

                Text("Bitcoin Wallet")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                Text("Track your holdings in real time")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .accessibilityIdentifier("splashScreen")
        .onAppear { animate = true }
    }
}

#Preview {
    SplashView()
}
