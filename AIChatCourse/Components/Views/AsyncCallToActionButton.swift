//
//  AsyncCallToActionButton.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 8/5/25.
//

import SwiftUI

struct AsyncCallToActionButton: View {
  var isLoading: Bool
  var title: String = "Save"
  var action: () -> Void
  
  var body: some View {
    ZStack {
      if isLoading {
        ProgressView()
          .tint(.white)
      } else {
        Text(title)
      }
    }
    .callToActionButton()
    .anyButton(.press) {
      action()
    }
    .disabled(isLoading)
  }
}

#Preview {
  @Previewable @State var isLoading = false
  
  AsyncCallToActionButton(isLoading: isLoading) {
    isLoading = true
    Task {
      try? await Task.sleep(for: .seconds(3))
      isLoading = false
    }
  }
  .padding()
}
