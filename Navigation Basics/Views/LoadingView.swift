//
//  LoadingView.swift
//  Navigation Basics
//


import SwiftUI

struct LoadingView: View {

    let isLoading: Bool
    let errorMessage: String?
    var retryAction: (() -> Void)? = nil

    var body: some View {

        Group {

            if isLoading {

                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)

                    Text("Loading...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            } else if let errorMessage {

                ContentUnavailableView {
                    Label(
                        "Something Went Wrong",
                        systemImage: "exclamationmark.triangle"
                    )
                } description: {
                    Text(errorMessage)
                } actions: {

                    if let retryAction {
                        Button("Try Again", action: retryAction)
                            .buttonStyle(.borderedProminent)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            }
        }
    }
}
