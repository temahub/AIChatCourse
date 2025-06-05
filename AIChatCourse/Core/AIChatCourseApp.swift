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
    }
  }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  var dependencies: Dependencies!
  
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    FirebaseApp.configure()
    
    #if MOCK
    dependencies = Dependencies(config: .mock(signedIn: true))
    #elseif DEV
    dependencies = Dependencies(config: .dev)
    #else
    dependencies = Dependencies(config: .prod)
    #endif
    
    return true
  }
}

enum BuildConfiguration {
  case mock(signedIn: Bool), dev, prod
}

@MainActor
struct Dependencies {
  let authManager: AuthManager
  let userManager: UserManager
  let aiManager: AIManager
  let avatarManager: AvatarManager
  let chatManager: ChatManager
  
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
    case .dev:
      authManager = AuthManager(service: FirebaseAuthService())
      userManager = UserManager(services: ProductionUserServices())
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
    case .prod:
      authManager = AuthManager(service: FirebaseAuthService())
      userManager = UserManager(services: ProductionUserServices())
      aiManager = AIManager(service: OpenAIService())
      avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
      chatManager = ChatManager(service: FirebaseChatService())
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
  }
}
