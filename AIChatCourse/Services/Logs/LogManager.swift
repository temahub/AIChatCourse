//
//  LogManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 13/6/25.
//

import Foundation

@MainActor
@Observable
class LogManager {
  private let services: [LogService]
  
  init(services: [LogService] = []) {
    self.services = services
  }
  
  func identifyUser(userId: String, name: String?, email: String?) {
    for service in services {
      service.identifyUser(userId: userId, name: name, email: email)
    }
  }
  
  func addUserProperties(dict: [String: Any]) {
    for service in services {
      service.addUserProperties(dict: dict)
    }
  }
  
  func deleteUserProfile() {
    for service in services {
      service.deleteUserProfile()
    }
  }
  
  func trackEvent(event: LoggableEvent) {
    for service in services {
      service.trackEvent(event: event)
    }
  }
  
  func trackScreenEvent(event: LoggableEvent) {
    for service in services {
      service.trackScreenEvent(event: event)
    }
  }
}
