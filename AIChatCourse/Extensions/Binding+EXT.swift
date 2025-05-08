//
//  Binding+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 9/5/25.
//

import SwiftUI

extension Binding where Value == Bool {
  init<T: Sendable>(ifNotNil value: Binding<T?>) {
    self.init {
      value.wrappedValue != nil
    } set: { newValue in
      if !newValue {
        value.wrappedValue = nil
      }
    }
  }
}
