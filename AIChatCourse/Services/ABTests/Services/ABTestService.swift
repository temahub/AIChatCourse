//
//  ABTestService.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 14/7/25.
//

import Foundation

@MainActor
protocol ABTestService: Sendable {
  var activeTests: ActiveABTests { get }
  func saveUpdatedConfig(updatedTests: ActiveABTests) throws
  func fetchUpdatedConfig() async throws -> ActiveABTests
}
