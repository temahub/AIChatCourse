//
//  OnboardingColorView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 30/4/25.
//

import SwiftUI

struct OnboardingColorView: View {
  @State private var selectedColor: Color?
  let profileColors: [Color] = [.red, .green, .orange, .blue, .mint, .purple, .cyan, .teal, .indigo]
  
  var body: some View {
    ScrollView {
      colorGrid
        .padding(24)
    }
    .safeAreaInset(edge: .bottom, alignment: .center, spacing: 16, content: {
      if let selectedColor {
        ZStack {
          ctaButton(selectedColor: selectedColor)
            .transition(AnyTransition.move(edge: .bottom))
        }
        .padding(24)
        .background(.background)
      }
    })
    .animation(.bouncy, value: selectedColor)
    .toolbar(.hidden, for: .navigationBar)
    .screenAppearAnalytics(name: "OnboardingColorView")
  }
  
  private var colorGrid: some View {
    LazyVGrid(
      columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3),
      alignment: .center,
      spacing: 16,
      pinnedViews: [.sectionHeaders],
      content: {
        Section(content: {
          ForEach(profileColors, id: \.self) { color in
            Circle()
              .fill(.accent)
              .overlay(
                color
                  .clipShape(Circle())
                  .padding(selectedColor == color ? 10 : 0)
              )
              .onTapGesture {
                selectedColor = color
              }
          }
        }, header: {
          Text("Select a profile color")
            .font(.headline)
        })
      }
    )
  }
  
  private func ctaButton(selectedColor: Color) -> some View {
    NavigationLink {
      OnboardingCompletedView(selectedColor: selectedColor)
    } label: {
      Text("Get Started")
        .callToActionButton()
    }
  }
}

#Preview {
  NavigationStack {
    OnboardingColorView()
  }
  .environment(AppState())
}
