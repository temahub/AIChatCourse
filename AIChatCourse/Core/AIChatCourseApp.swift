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
    }
  }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    FirebaseApp.configure()
    
    return true
  }
}
