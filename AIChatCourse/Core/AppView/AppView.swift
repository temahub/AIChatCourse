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
        TabBarView()
      },
      onboardingView: {
        WelcomeView()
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
