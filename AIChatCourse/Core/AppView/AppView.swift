//
//  AppView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

// Tab bar    --> signed in
// Onboarding --> signed out

struct AppView: View {
  @AppStorage("showTabbarView") var showTabBar: Bool = false
  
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
  }
}

#Preview("AppView - Tabbar") {
  AppView(showTabBar: true)
}

#Preview("AppView - Onboarding") {
  AppView(showTabBar: false)
}
