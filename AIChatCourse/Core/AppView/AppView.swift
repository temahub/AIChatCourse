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
  @Environment(PurchaseManager.self) private var purchaseManager
  @Environment(\.scenePhase) private var scenePhase
  @State var appState: AppState = AppState()
  
  var body: some View {
    RootView(
      delegate: RootDelegate(
        onApplicationDidAppear: nil,
        onApplicationWillEnterForeground: { _ in
          Task {
            await checkUserStatus()
          }
        },
        onApplicationDidBecomeActive: nil,
        onApplicationWillResignActive: nil,
        onApplicationDidEnterBackground: nil,
        onApplicationWillTerminate: nil
      )) {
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
    //    .onChange(of: scenePhase, { oldValue, newValue in
    //      switch newValue {
    //      case .active:
    //        break
    //      case .background:
    //        break
    //      case .inactive:
    //        break
    //      default:
    //        break
    //      }
    //    })
//        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification), perform: { _ in
//          /// do something
//          Task {
//            await checkUserStatus()
//          }
//        })
        .onNotificationReceived(name: UIApplication.willEnterForegroundNotification, action: { _ in
          Task {
            await checkUserStatus()
          }
        })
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
  }
  
  private func checkUserStatus() async {
    if let user = authManager.auth {
      /// User is authenticated
      logManager.trackEvent(event: Event.existingAuthStart)
      
      do {
        try await userhManager.logIn(auth: user, isNewUser: false)
        try await purchaseManager.logIn(
          userID: user.uid,
          attributes: PurchaseProfileAttributes(
            email: user.email,
            firebaseAppInstanceId: FirebaseAnalyticsService.appInstanceID,
            mixpanelDistinctId: MixpanelService.distinctId
          )
        )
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
        try await purchaseManager.logIn(
          userID: result.user.uid,
          attributes: PurchaseProfileAttributes(
            firebaseAppInstanceId: FirebaseAnalyticsService.appInstanceID,
            mixpanelDistinctId: MixpanelService.distinctId
          )
        )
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
