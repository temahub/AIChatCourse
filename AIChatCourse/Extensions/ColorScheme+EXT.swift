//
//  ColorScheme+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/6/25.
//

import SwiftUI

extension ColorScheme {
  var backgroundPrimary: Color {
    self == .dark ? Color(uiColor: .secondarySystemBackground) :
    Color(uiColor: .systemBackground)
  }
  
  var backgroundSecondary: Color {
    self == .dark ? Color(uiColor: .systemBackground) :
    Color(uiColor: .secondarySystemBackground)
  }
}
