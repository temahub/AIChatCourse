//
//  OnboardingCompletedView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 26/4/25.
//

import SwiftUI

struct OnboardingCompletedView: View {
  @Environment(AppState.self) private var root
  
  var body: some View {
    VStack {
      Text("Onboarding Completed!")
        .font(.title)
        .fontWeight(.medium)
        .frame(maxHeight: .infinity)
      
      Button {
        // finish onboarding and enter the app!
        onFinishButtonPresed()
      } label: {
        Text("Finish")
          .callToActionButton()
      }
    }
    .padding()
  }
  
  private func onFinishButtonPresed() {
    // other logic to complete Onboarding
    root.updateViewState(showTabBarView: true)
  }
}

#Preview {
  OnboardingCompletedView()
    .environment(AppState())
}
