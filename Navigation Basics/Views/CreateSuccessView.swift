//
//  CreateSuccessView.swift
//  Navigation Basics
//
//  Animation plays when recipe created in CreateView

import SwiftUI

struct CreateSuccessView: View {

    @Binding var isShowing: Bool

    var onViewRecipes: () -> Void

    @State private var circleScale: CGFloat = 0.1
    @State private var checkOpacity = 0.0
    @State private var contentOpacity = 0.0

    var body: some View {

        VStack(spacing: 20) {

            // Animated checkmark
            ZStack {
                Circle()
                    .fill(Color.appAccentColor.opacity(0.15))
                    .frame(width: 110, height: 110)
                    .scaleEffect(circleScale)

                Circle()
                    .fill(Color.appAccentColor)
                    .frame(width: 80, height: 80)
                    .scaleEffect(circleScale)

                Image(systemName: "checkmark")
                    .font(.system(size: 35, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(checkOpacity)
                    .scaleEffect(checkOpacity)
            }

            VStack(spacing: 8) {

                Text("Recipe Created!")
                    .font(.title.bold())

                Text("Your recipe has been added to your cookbook.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .opacity(contentOpacity)

            Button {
                isShowing = false
                onViewRecipes()
            } label: {
                Text("View My Recipes")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.appAccentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .opacity(contentOpacity)
        }
        .padding(30)
        .background(Color.appSecondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(30)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                circleScale = 1
            }

            withAnimation(.easeIn(duration: 0.35).delay(0.35)) {
                checkOpacity = 1
            }

            withAnimation(.easeIn(duration: 0.4).delay(0.55)) {
                contentOpacity = 1
            }
        }
    }
}


