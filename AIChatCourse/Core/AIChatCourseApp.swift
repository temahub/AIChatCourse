//
//  AIChatCourseApp.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 23/4/25.
//

import SwiftUI
import FirebaseCore
import SwiftfulUtilities

@main
struct AppEntryPoint {
  static func main() {
    if Utilities.isUnitTesting {
      TestingApp.main()
    } else {
      AIChatCourseApp.main()
    }
  }
}

struct TestingApp: App {
  var body: some Scene {
    WindowGroup {
      Text("Testing")
    }
  }
}

struct AIChatCourseApp: App {
  // register app delegate for Firebase setup
  @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
  
  var body: some Scene {
    WindowGroup {
      AppView()
        .environment(delegate.dependencies.authManager)
        .environment(delegate.dependencies.userManager)
        .environment(delegate.dependencies.aiManager)
        .environment(delegate.dependencies.avatarManager)
        .environment(delegate.dependencies.chatManager)
        .environment(delegate.dependencies.logManager)
        .environment(delegate.dependencies.pushManager)
        .environment(delegate.dependencies.abTestManager)
        .environment(delegate.dependencies.purchaseManager)
    }
  }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  var dependencies: Dependencies!
  
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
//    FirebaseApp.configure()
    
    let config: BuildConfiguration
    
    #if MOCK
    config = .mock(signedIn: true)
    #elseif DEV
    config = .dev
    #else
    config = .prod
    #endif
    
    config.configure()
    dependencies = Dependencies(config: config)
    
    return true
  }
}

enum BuildConfiguration {
  case mock(signedIn: Bool), dev, prod
  
  func configure() {
    switch self {
    case .mock:
      // Mock build does not run Firebase
      break
    case .dev:
      let plist = Bundle.main.path(forResource: "GoogleService-Info-Dev", ofType: "plist")!
      let options = FirebaseOptions(contentsOfFile: plist)!
      FirebaseApp.configure(options: options)
    case .prod:
      let plist = Bundle.main.path(forResource: "GoogleService-Info-Prod", ofType: "plist")!
      let options = FirebaseOptions(contentsOfFile: plist)!
      FirebaseApp.configure(options: options)
    }
  }
}

@MainActor
struct Dependencies {
  let authManager: AuthManager
  let userManager: UserManager
  let aiManager: AIManager
  let avatarManager: AvatarManager
  let chatManager: ChatManager
  let logManager: LogManager
  let pushManager: PushManager
  let abTestManager: ABTestManager
  let purchaseManager: PurchaseManager
  
  init(config: BuildConfiguration) {
    
    // Mock - mock dependencies
    // Development - production dependencies + some extra dev tools
    // Production - production dependencies
    
    switch config {
    case .mock(signedIn: let signedIn):
      logManager = LogManager(services: [
        ConsoleService(printParameters: true)
      ])
      authManager = AuthManager(service: MockAuthService(user: signedIn ? .mock() : nil), logManager: logManager)
      userManager = UserManager(services: MockUserServices(user: signedIn ? .mock : nil), logManager: logManager)
      aiManager = AIManager(service: MockAIService())
      avatarManager = AvatarManager(remote: MockAvatarService(), local: MockLocalAvatarPersistence())
      chatManager = ChatManager(service: MockChatService())
      abTestManager = ABTestManager(service: MockABTestService(), logManager: logManager)
      purchaseManager = PurchaseManager(service: MockPurchaseService(), logManager: logManager)
    case .dev:
      logManager = LogManager(services: [
        ConsoleService(), FirebaseAnalyticsService(), MixpanelService(token: Keys.mixpanel, loggingEnabled: false)
      ])
      authManager = AuthManager(service: FirebaseAuthService(), logManager: logManager)
      userManager = UserManager(services: ProductionUserServices(), logManager: logManager)
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
      abTestManager = ABTestManager(service: LocalABTestService(), logManager: logManager)
      purchaseManager = PurchaseManager(
//        service: StoreKitPurchaseService(),
        service: RevenueCatPurchaseService(apiKey: Keys.revenueCat ),
        logManager: logManager
      )
    case .prod:
      logManager = LogManager(services: [
        FirebaseAnalyticsService(), MixpanelService(token: Keys.mixpanel, loggingEnabled: false)
      ])
      authManager = AuthManager(service: FirebaseAuthService(), logManager: logManager)
      userManager = UserManager(services: ProductionUserServices(), logManager: logManager)
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
      abTestManager = ABTestManager(service: FirebaseABTestService(), logManager: logManager)
      purchaseManager = PurchaseManager(service: StoreKitPurchaseService(), logManager: logManager)
    }
    
    pushManager = PushManager(logManager: logManager)
  }
}

extension View {
  func previewEnvironment() -> some View {
    self
      .environment(AIManager(service: MockAIService()))
      .environment(UserManager(services: MockUserServices(user: .mock)))
      .environment(AuthManager(service: MockAuthService(user: .mock())))
      .environment(AvatarManager(remote: MockAvatarService()))
      .environment(AppState())
      .environment(ChatManager(service: MockChatService()))
      .environment(LogManager(services: []))
      .environment(PushManager())
      .environment(ABTestManager(service: MockABTestService()))
      .environment(PurchaseManager(service: MockPurchaseService()))
  }
}
