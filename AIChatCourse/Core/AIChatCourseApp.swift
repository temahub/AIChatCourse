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
      EnvironmentBuilderView {
        AppView()
      }
    }
  }
}

struct EnvironmentBuilderView<Content: View>: View {
  @ViewBuilder var content: () -> Content
  
  var body: some View {
    content()
      .environment(AuthManager(service: FirebaseAuthService()))
      .environment(UserManager(service: FirebaseUserService()))
  }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    FirebaseApp.configure()
    
    return true
  }
}
