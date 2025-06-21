//
//  AppView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI
import SwiftfulUtilities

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
    .screenAppearAnalytics(name: "AppView")
    .task {
      await checkUserStatus()
    }
    .task {
      try? await Task.sleep(for: .seconds(2))
      await showATTPromptIfNeeded()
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
      logManager.trackEvent(event: Event.existingAuthStart)
      
      do {
        try await userhManager.logIn(auth: user, isNewUser: false)
      } catch {
        logManager.trackEvent(event: Event.existingAuthFail(error: error))
        try? await Task.sleep(for: .seconds(5))
        await checkUserStatus()
      }
    } else {
      /// User is not authenticated
      logManager.trackEvent(event: Event.anonAuthStart)
      do {
        let result = try await authManager.signInAnonymously()
        
        // log in to app
        logManager.trackEvent(event: Event.anonAuthSuccess)
        // log in
        try await userhManager.logIn(auth: result.user, isNewUser: result.isNewUser)
      } catch {
        logManager.trackEvent(event: Event.anonAuthFail(error: error))
        try? await Task.sleep(for: .seconds(5))
        await checkUserStatus()
      }
    }
  }
}

private extension AppView {
  private func showATTPromptIfNeeded() async {
    #if !DEBUG
    let status = await AppTrackingTransparencyHelper.requestTrackingAuthorization()
    logManager.trackEvent(event: Event.attStatus(dict: status.eventParameters))
    #endif
  }
}

private extension AppView {
  private enum Event: LoggableEvent {
    case existingAuthStart
    case existingAuthFail(error: Error)
    
    case anonAuthStart
    case anonAuthSuccess
    case anonAuthFail(error: Error)
    
    case attStatus(dict: [String: Any])
    
    var eventName: String {
      switch self {
      case .existingAuthStart:    return "AppView_ExisitngAuthStart"
      case .existingAuthFail:     return "AppView_ExistingAuthFail"
      case .anonAuthStart:        return "AppView_AnonAuthStart"
      case .anonAuthSuccess:      return "AppView_AnonAuthSuccess"
      case .anonAuthFail:         return "AppView_AnonAuthFail"
      case .attStatus:            return "AppView_ATTStatus"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .existingAuthFail(error: let error), .anonAuthFail(error: let error):
        return error.eventParameters
      case .attStatus(dict: let dict):
        return dict
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .existingAuthFail, .anonAuthFail:
        return .severe
      default:
        return .analytic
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
