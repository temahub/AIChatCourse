//
//  ABTestManager.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 6/7/25.
//

import Foundation

@MainActor
@Observable
class ABTestManager {
  private let service: ABTestService
  private let logManager: LogManager?
  var activeTests: ActiveABTests
  
  init(service: ABTestService, logManager: LogManager? = nil) {
    self.service = service
    self.activeTests = service.activeTests
    self.logManager = logManager
    self.configure()
  }
  
  private func configure() {
    Task {
      do {
        activeTests = try await service.fetchUpdatedConfig()
        logManager?.trackEvent(event: Event.fetchRemoteConfigSuccess)
        logManager?.addUserProperties(dict: activeTests.eventParameters, isHighPriority: false)
      } catch {
        logManager?.trackEvent(event: Event.fetchRemoteConfigFail(error: error))
      }
    }
  }
  
  func override(updatedTests: ActiveABTests) throws {
    try service.saveUpdatedConfig(updatedTests: updatedTests)
    configure()
  }
  
  private enum Event: LoggableEvent {
    case fetchRemoteConfigSuccess
    case fetchRemoteConfigFail(error: Error)
    
    var eventName: String {
      switch self {
      case .fetchRemoteConfigSuccess:   return "ABMan_FetchRemote_Success"
      case .fetchRemoteConfigFail:      return "ABMan_FetchRemote_Fail"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .fetchRemoteConfigFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .fetchRemoteConfigFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}
