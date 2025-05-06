//
//  View+EXT.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 26/4/25.
//

import SwiftUI

extension View {
  func callToActionButton() -> some View {
    self
      .font(.headline)
      .foregroundStyle(.white)
      .frame(maxWidth: .infinity)
      .frame(height: 55)
      .background(.accent, in: .rect(cornerRadius: 16))
  }
  
  func badgeButton() -> some View {
    self
      .font(.caption)
      .fontWeight(.bold)
      .foregroundStyle(.white)
      .padding(.horizontal, 8)
      .padding(.vertical, 6)
      .background(.blue)
      .clipShape(.rect(cornerRadius: 6))
  }
  
  func tappableBackground() -> some View {
    background(Color.black.opacity(0.001))
  }
  
  func removeListRowFormatting() -> some View {
    self
      .contentMargins(.horizontal, 20, for: .scrollContent)
      .listRowInsets(EdgeInsets())
      .listRowBackground(Color.clear)
  }
  
  func wrapForListStability() -> some View {
    ZStack { self }
  }
  
  func addingGradientBackgroundForText() -> some View {
    background(
      LinearGradient(colors: [
        Color.black.opacity(0),
        Color.black.opacity(0.3),
        Color.black.opacity(0.4)
      ], startPoint: .top, endPoint: .bottom)
    )
  }
  
  func removeFirstAndLastListRowSeparators(index: Int, count: Int) -> some View {
    self
    // Hide the top divider for the first row.
    .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
    // Hide the bottom divider for the last row.
    .listRowSeparator(index == count - 1 ? .hidden : .automatic, edges: .bottom)
  }
}
