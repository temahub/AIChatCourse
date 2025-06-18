//
//  Error+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 18/6/25.
//

import Foundation

extension Error {
  var eventParameters: [String: Any] {
    [
      "error_description": localizedDescription
    ]
  }
}
