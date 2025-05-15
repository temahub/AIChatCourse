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
        Text(subtitile)
          .font(.body)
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
  }
}

private extension CreateAccountView {
  /// Works with paid Apple Developer Account
  private func onSignInApplePressed() {
    Task {
      do {
        let result = try await authManager.signInApple()
        print("Did sign in with Apple! \(result.user.uid)")
        
        try await userhManager.logIn(auth: result.user, isNewUser: result.isNewUser)
        print("Did log in")
        
        onDidSignIn?(result.isNewUser)
        dismiss()
      } catch {
        print("Error sign in with Apple")
      }
    }
  }
}

#Preview {
  CreateAccountView()
}
