//
//  OnboardingIntroView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 10/7/25.
//

import SwiftUI

struct OnboardingCommunityView: View {
  var body: some View {
    VStack {
      Group {
        Text("Join out community with over ")
        +
        Text("1000+ ")
          .foregroundStyle(.accent)
          .fontWeight(.semibold)
        +
        Text("custom avatars!\n\nAsk them questions or have a casual conversation.")
      }
      .baselineOffset(6)
      .frame(maxHeight: .infinity)
      .padding(24)
      
      NavigationLink {
        OnboardingColorView()
      } label: {
        Text("Continue")
          .callToActionButton()
      }
    }
    .padding(24)
    .font(.title3)
    .toolbar(.hidden, for: .navigationBar)
    .screenAppearAnalytics(name: "OnboardingCommunityView")
  }
}

#Preview {
  NavigationStack {
    OnboardingCommunityView()
      .previewEnvironment()
  }
}
