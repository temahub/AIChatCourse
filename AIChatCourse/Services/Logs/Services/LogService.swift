//
//  LogService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 15/6/25.
//

import Foundation

protocol LogService {
  func identifyUser(userId: String, name: String?, email: String?)
  func addUserProperties(dict: [String: Any], isHighPriority: Bool)
  func deleteUserProfile()
  
  func trackEvent(event: LoggableEvent)
  func trackScreenEvent(event: LoggableEvent)
}
