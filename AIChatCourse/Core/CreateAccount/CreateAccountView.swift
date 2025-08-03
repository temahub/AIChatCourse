//
//  CreateAccountView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 7/5/25.
//

import SwiftUI

struct CreateAccountView: View {
  @Environment(AuthManager.self) private var authManager
  @Environment(UserManager.self) private var userhManager
  @Environment(LogManager.self) private var logManager
  @Environment(PurchaseManager.self) private var purchaseManager
  @Environment(\.dismiss) private var dismiss
  
  var title: String = "Create Account?"
  var subtitile: String = "Don't loose your data! Connect to SSO provider to save your account."
  
  var onDidSignIn: ((_ isNewUser: Bool) -> Void)?
  
  var body: some View {
    VStack(spacing: 24) {
      VStack(alignment: .leading, spacing: 8) {
        Text(title)
          .font(.largeTitle)
          .fontWeight(.semibold)
          .lineLimit(1)
          .minimumScaleFactor(0.5)
        Text(subtitile)
          .font(.body)
          .lineLimit(4)
          .minimumScaleFactor(0.5)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      
      SignInWithAppleButtonView(
        type: .signUp,
        style: .black,
        cornerRadius: 10
      )
      .frame(height: 50)
      .anyButton(.press, action: {
        
      })
      
      Spacer()
    }
    .padding(16)
    .padding(.top, 40)
    .screenAppearAnalytics(name: "CreateAccountView")
  }
}

private extension CreateAccountView {
  /// Works with paid Apple Developer Account
  private func onSignInApplePressed() {
    logManager.trackEvent(event: Event.appleAuthStart)
    
    Task {
      do {
        let result = try await authManager.signInApple()
        logManager.trackEvent(event: Event.appleAuthSuccess(auth: result.user, isNewUser: result.isNewUser))
        
        try await userhManager.logIn(auth: result.user, isNewUser: result.isNewUser)
        try await purchaseManager.logIn(
          userID: result.user.uid,
          attributes: PurchaseProfileAttributes(
            email: result.user.email,
            firebaseAppInstanceId: FirebaseAnalyticsService.appInstanceID,
            mixpanelDistinctId: MixpanelService.distinctId
          )
        )
        logManager.trackEvent(event: Event.appleAuthLoginSuccess(auth: result.user, isNewUser: result.isNewUser))
        
        onDidSignIn?(result.isNewUser)
        dismiss()
      } catch {
        logManager.trackEvent(event: Event.appleAuthFail(error: error))
      }
    }
  }
}

private extension CreateAccountView {
  private enum Event: LoggableEvent {
    case appleAuthStart
    case appleAuthSuccess(auth: UserAuthInfo, isNewUser: Bool)
    case appleAuthLoginSuccess(auth: UserAuthInfo, isNewUser: Bool)
    case appleAuthFail(error: Error)
    
    var eventName: String {
      switch self {
      case .appleAuthStart:       return "CreateAccountView_AppleAuth_Start"
      case .appleAuthSuccess:     return "CreateAccountView_AppleAuth_Success"
      case .appleAuthLoginSuccess:     return "CreateAccountView_AppleAuth_LoginSuccess"
      case .appleAuthFail:        return "CreateAccountView_AppleAuth_Fail"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .appleAuthSuccess(auth: let user, isNewUser: let isNewUser), .appleAuthLoginSuccess(auth: let user, isNewUser: let isNewUser):
        var dict = user.eventParameters
        dict["is_new_user"] = isNewUser
        return dict
        
      case .appleAuthFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .appleAuthFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}

#Preview {
  CreateAccountView()
    .previewEnvironment()
}
