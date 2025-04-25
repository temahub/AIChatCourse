//
//  AppViewBuilder.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct AppViewBuilder<TabbarView: View, OnboardingView: View>: View {
  var showTabBar: Bool = false
  @ViewBuilder var tabbarView: TabbarView
  @ViewBuilder var onboardingView: OnboardingView
  
  var body: some View {
    ZStack {
      if showTabBar {
        tabbarView
          .transition(.move(edge: .trailing))
      } else {
        onboardingView
          .transition(.move(edge: .leading))
      }
    }
    .animation(.smooth, value: showTabBar)
  }
}

private struct PreviewView: View {
  @State private var showTabBar: Bool = false
  
  var body: some View {
    AppViewBuilder(
      showTabBar: showTabBar,
      tabbarView: {
        ZStack {
          LinearGradient(
            colors: [.red, .red.opacity(0.8)], // Define the gradient colors
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
          .ignoresSafeArea() // Make it span the entire screen
          Text("Tab bar")
        }
      },
      onboardingView: {
        ZStack {
          LinearGradient(
            colors: [.indigo, .blue], // Define the gradient colors
            startPoint: .topLeading,
            endPoint: .bottomTrailing
          )
          .ignoresSafeArea() // Make it span the entire screen
          Text("Onboarding view")
        }
      }
    )
    .onTapGesture {
      showTabBar.toggle()
    }
  }
}

#Preview {
  PreviewView()
}
