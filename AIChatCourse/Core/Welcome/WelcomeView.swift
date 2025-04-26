//
//  WelcomeView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct WelcomeView: View {
  var body: some View {
    NavigationStack {
      VStack {
        Text("Welcome!")
          .font(.title)
          .fontWeight(.medium)
          .frame(maxHeight: .infinity)
        
        NavigationLink {
          OnboardingCompletedView()
        } label: {
          Text("Get Started")
            .callToActionButton()
        }
      }
      .padding()
    }
  }
}

#Preview {
  WelcomeView()
}
