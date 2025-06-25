//
//  WelcomeView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct WelcomeView: View {
  @Environment(AppState.self) private var root
  @Environment(LogManager.self) private var logManager
  
  @State var imageName: String = Constants.randomImage
  @State private var showSignInView: Bool = false
  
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
    .screenAppearAnalytics(name: "WelcomeView")
    .sheet(isPresented: $showSignInView) {
      CreateAccountView(
        title: "Sign in",
        subtitile: "Connect to an existing account.",
        onDidSignIn: { isNewUSer in
          handleDidSignIn(isNewUser: isNewUSer)
        }
      )
        .presentationDetents([.medium])
    }
  }
  
  private var titleSection: some View {
    VStack(spacing: 8) {
      Text("AI Chat 🤙")
        .font(.largeTitle)
        .fontWeight(.semibold)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
      
      Text("YouTube @SwiftfulThinking")
        .font(.caption)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
      
    }
  }
  
  private var ctaButtons: some View {
    VStack(spacing: 8) {
      NavigationLink {
        OnboardingIntroView()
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
          onSignInPressed()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.3)
    }
  }
  
  private var policyLinks: some View {
    HStack(spacing: 8) {
      Link(destination: URL(string: Constants.termsOfSerficeURL)!) {
        Text("Terms of Service")
          .lineLimit(1)
          .minimumScaleFactor(0.5)
      }
      
      Circle()
        .fill(.accent)
        .frame(width: 4, height: 4)
      
      Link(destination: URL(string: Constants.privacyPolicyURL)!) {
        Text("Privacy Policy")
          .lineLimit(1)
          .minimumScaleFactor(0.5)
      }
    }
  }
  
  private func handleDidSignIn(isNewUser: Bool) {
    logManager.trackEvent(event: Event.didSignIn(isNewUser: isNewUser))
    
    if isNewUser {
      // Do nothing, user goes through onboarding
    } else {
      // Push into tabbar view
      root.updateViewState(showTabBarView: true)
    }
  }
  
  private func onSignInPressed() {
    showSignInView = true
    logManager.trackEvent(event: Event.signInPressed)
  }
}

private extension WelcomeView {
  private enum Event: LoggableEvent {
    case didSignIn(isNewUser: Bool)
    case signInPressed
    
    var eventName: String {
      switch self {
      case .didSignIn:        return "WelcomeView_DidSignIn"
      case .signInPressed:    return "WelcomeView_SignIn_Pressed"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .didSignIn(isNewUser: let isNewUser):
        return ["is_new_user": isNewUser]
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      default:
        return .analytic
      }
    }
  }
}

#Preview {
  WelcomeView()
    .environment(AppState())
    .previewEnvironment()
}
