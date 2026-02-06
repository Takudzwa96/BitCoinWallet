//
//  ContentView.swift
//  BitCoinWallet
//
//  Created by Takudzwa Raisi on 2026/02/05.
//

import SwiftUI

/// Main wallet screen with input and currency list.
struct ContentView: View {
    @StateObject private var viewModel: WalletViewModel

    init(viewModel: WalletViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationView {
            ZStack {
                background
                ScrollView {
                    VStack(spacing: 20) {
                        header
                        amountInput
                        ratesList
                        footer
                    }
                    .padding()
                }
            }
            .navigationTitle("Bitcoin Wallet")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Refresh") {
                        Task { await viewModel.refresh(forceRefresh: true) }
                    }
                    .accessibilityIdentifier("refreshButton")
                }
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Holdings")
                        .font(.title2.bold())
                    Text("Live conversion for BTC")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                if viewModel.isLoading {
                    ProgressView()
                }
            }
            if let message = viewModel.errorMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.08))
                    .cornerRadius(10)
            }
        }
    }

    private var amountInput: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bitcoin Amount")
                .font(.footnote.weight(.semibold))
                .foregroundColor(.secondary)
            HStack(spacing: 12) {
                Image(systemName: "bitcoinsign.circle.fill")
                    .foregroundColor(.orange)
                    .font(.title2)
                TextField("0.00", text: Binding(
                    get: { viewModel.bitcoinAmountText },
                    set: { viewModel.updateAmountText($0) }
                ))
                .keyboardType(.decimalPad)
                .font(.title3.weight(.semibold))
                .accessibilityIdentifier("btcAmountField")
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(14)
        }
    }

    private var ratesList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Value by Currency")
                .font(.footnote.weight(.semibold))
                .foregroundColor(.secondary)
            VStack(spacing: 12) {
                ForEach(viewModel.rows) { row in
                    HStack(spacing: 12) {
                        Text(row.code.displayName)
                            .font(.headline)
                            .frame(width: 56, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.formattedValue)
                                .font(.headline)
                            Text("Per your BTC holdings")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        ChangeBadge(direction: row.changeDirection)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
                }
            }
            .accessibilityIdentifier("ratesList")
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Last updated: \(viewModel.lastUpdatedText)")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var background: some View {
        LinearGradient(
            colors: [Color(.systemBackground), Color(.secondarySystemBackground).opacity(0.4)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

/// Small badge indicating daily movement direction.
struct ChangeBadge: View {
    let direction: ChangeDirection

    var body: some View {
        let color: Color
        let symbol: String
        let text: String
        switch direction {
        case .up:
            color = .green
            symbol = "arrow.up"
            text = "Up"
        case .down:
            color = .red
            symbol = "arrow.down"
            text = "Down"
        case .flat:
            color = .gray
            symbol = "minus"
            text = "Flat"
        }
        return HStack(spacing: 6) {
            Image(systemName: symbol)
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .background(color.opacity(0.12))
        .foregroundColor(color)
        .cornerRadius(10)
        .accessibilityLabel(direction.rawValue)
    }
}

#Preview {
    ContentView(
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
