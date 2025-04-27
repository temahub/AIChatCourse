//
//  WelcomeView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct WelcomeView: View {
  @State var imageName: String = Constants.randomImage
  
  var body: some View {
    NavigationStack {
      VStack {
        ImageLoaderView(urlString: imageName)
          .ignoresSafeArea()
          .frame(maxWidth: 600, maxHeight: 600)
        
        titleSection
          .padding(.top, 24)
        
        ctaButtons
          .padding()
        
        policyLinks
      }
    }
  }
  
  private var titleSection: some View {
    VStack(spacing: 8) {
      Text("AI Chat 🤙")
        .font(.largeTitle)
        .fontWeight(.semibold)
      
      Text("YouTube @SwiftfulThinking")
        .font(.caption)
        .foregroundStyle(.secondary)
      
    }
  }
  
  private var ctaButtons: some View {
    VStack(spacing: 8) {
      NavigationLink {
        OnboardingCompletedView()
      } label: {
        Text("Get Started")
          .callToActionButton()
      }
      
      Text("Already have an account? Sign in!")
        .underline()
        .font(.body)
        .padding(8)
        .tappableBackground()
        .onTapGesture {
          /// Add funcionality!
        }
    }
  }
  
  private var policyLinks: some View {
    HStack(spacing: 8) {
      Link(destination: URL(string: Constants.termsOfSerficeURL)!) {
        Text("Terms of Service")
      }
      
      Circle()
        .fill(.accent)
        .frame(width: 4, height: 4)
      
      Link(destination: URL(string: Constants.privacyPolicyURL)!) {
        Text("Privacy Policy")
      }
    }
  }
}

#Preview {
  WelcomeView()
}
