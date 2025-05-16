//
//  OnboardingCompletedView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 26/4/25.
//

import SwiftUI

struct OnboardingCompletedView: View {
  @Environment(AppState.self) private var root
  @Environment(UserManager.self) private var userManager
  @State private var isCompletingProfileSetup: Bool = false
  var selectedColor: Color = .orange
  
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Setup complete!")
        .font(.largeTitle)
        .fontWeight(.semibold)
        .foregroundStyle(selectedColor)
      
      Text("We've set up your profile and you're ready to start chatting.")
        .font(.title)
        .fontWeight(.medium)
        .foregroundStyle(.secondary)
    }
    .frame(maxHeight: .infinity)
    .safeAreaInset(edge: .bottom, content: {
      AsyncCallToActionButton(
        isLoading: isCompletingProfileSetup,
        title: "Finish",
        action: onFinishButtonPresed
      )
    })
    .padding(24)
    .toolbar(.hidden, for: .navigationBar)
  }
  
  private func onFinishButtonPresed() {
    isCompletingProfileSetup = true
    Task {
      let hex = selectedColor.asHex()
      try await
      userManager.markOnboardingCompleteForCurrentUser(profileColorHex: hex)
      
      // dismiss screen
      isCompletingProfileSetup = false
      root.updateViewState(showTabBarView: true)
    }
  }
}

#Preview {
  OnboardingCompletedView(selectedColor: .mint)
    .environment(UserManager(services: MockUserServices()))
    .environment(AppState())
}
