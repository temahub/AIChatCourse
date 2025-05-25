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
    
    dependencies = Dependencies()
    
    return true
  }
}

@MainActor
struct Dependencies {
  let authManager: AuthManager
  let userManager: UserManager
  let aiManager: AIManager
  let avatarManager: AvatarManager
  let chatManager: ChatManager
  
  init() {
    authManager = AuthManager(service: FirebaseAuthService())
    userManager = UserManager(services: ProductionUserServices())
    aiManager = AIManager(service: OpenAIService())
    avatarManager = AvatarManager(remote: FirebaseAvatarService(), local: SwiftDataLocalAvatarPersistence())
    chatManager = ChatManager(service: FirebaseChatService())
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
