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
  @Environment(AuthManager.self) private var authManager
  @Environment(UserManager.self) private var userhManager
  @Environment(LogManager.self) private var logManager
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
    .onAppear {
      let event = AnyLoggableEvent(
        eventName: "MyNewEvent",
        parameters: UserModel.mock.eventParameters,
        type: .analytic
      )
      
      logManager.trackEvent(event: event)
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
    if let user = authManager.auth {
      /// User is authenticated
      print("User is already authenticated: \(user.uid)")
      
      do {
        try await userhManager.logIn(auth: user, isNewUser: false)
      } catch {
        print("Failed to lig in to auth to existing user: \(error)")
        try? await Task.sleep(for: .seconds(5))
        await checkUserStatus()
      }
    } else {
      /// User is not authenticated
      do {
        let result = try await authManager.signInAnonymously()
        
        // log in to app
        print("Sign in anonymous success: \(result.user.uid)")
        // log in
        try await userhManager.logIn(auth: result.user, isNewUser: result.isNewUser)
      } catch {
        print("Failed to sign in anonymously and log in: \(error)")
        try? await Task.sleep(for: .seconds(5))
        await checkUserStatus()
      }
    }
  }
}

#Preview("AppView - Tabbar") {
  AppView(appState: AppState(showTabBar: true))
    .environment(UserManager(services: MockUserServices(user: .mock)))
    .environment(AuthManager(service: MockAuthService(user: .mock())))
    .previewEnvironment()
}

#Preview("AppView - Onboarding") {
  AppView(appState: AppState(showTabBar: false))
    .environment(UserManager(services: MockUserServices(user: nil)))
    .environment(AuthManager(service: MockAuthService(user: nil)))
    .previewEnvironment()
}
