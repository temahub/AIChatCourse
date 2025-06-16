//
//  AIChatCourseApp.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 23/4/25.
//

import SwiftUI
import FirebaseCore

@main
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
  
  init(config: BuildConfiguration) {
    
    // Mock - mock dependencies
    // Development - production dependencies + some extra dev tools
    // Production - production dependencies
    
    switch config {
    case .mock(signedIn: let signedIn):
      authManager = AuthManager(service: MockAuthService(user: signedIn ? .mock() : nil))
      userManager = UserManager(services: MockUserServices(user: signedIn ? .mock : nil))
      aiManager = AIManager(service: MockAIService())
      avatarManager = AvatarManager(remote: MockAvatarService(), local: MockLocalAvatarPersistence())
      chatManager = ChatManager(service: MockChatService())
      logManager = LogManager(services: [
        ConsoleService(printParameters: true)
      ])
    case .dev:
      authManager = AuthManager(service: FirebaseAuthService())
      userManager = UserManager(services: ProductionUserServices())
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
      logManager = LogManager(services: [
        ConsoleService(), FirebaseAnalyticsService(), MixpanelService(token: Keys.mixpanel, loggingEnabled: false)
      ])
    case .prod:
      authManager = AuthManager(service: FirebaseAuthService())
      userManager = UserManager(services: ProductionUserServices())
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
      logManager = LogManager(services: [
        FirebaseAnalyticsService(), MixpanelService(token: Keys.mixpanel, loggingEnabled: false)
      ])
    }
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
  }
}
