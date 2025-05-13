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
  @Environment(\.authService) private var authService
  @State var appState: AppState = AppState()
  
  var body: some View {
    AppViewBuilder(
      showTabBar: appState.showTabBar,
      tabbarView: {
        TabBarView()
      },
      onboardingView: {
        WelcomeView()
      }
    )
    .environment(appState)
    .task {
      await checkUserStatus()
    }
    .onChange(of: appState.showTabBar) { _, newValue in
      if !newValue {
        Task {
          await checkUserStatus()
        }
      }
    }
  }
  
  private func checkUserStatus() async {
    if let user = authService.getAuthenticatedUser() {
      /// User is authenticated
      print("User is already authenticated: \(user.uid)")
    } else {
      /// User is not authenticated
      do {
        let result = try await authService.signInAnonymously()
        
        // log in to app
        print("Sign in anonymous success: \(result.user.uid)")
      } catch {
        print(error)
      }
    }
  }
}

#Preview("AppView - Tabbar") {
  AppView(appState: AppState(showTabBar: true))
}

#Preview("AppView - Onboarding") {
  AppView(appState: AppState(showTabBar: false))
}
