//
//  SettingsView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 26/4/25.
//

import SwiftUI

struct SettingsView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(AppState.self) private var appState
  @Environment(AuthManager.self) private var authManager
  @Environment(AvatarManager.self) private var avatarManager
  @Environment(UserManager.self) private var userManager
  @Environment(ChatManager.self) private var chatManager
  
  @State private var isPremium: Bool = false
  @State private var isAnonymousUser: Bool = true
  @State private var showCreateAccountView: Bool = false
  @State private var showAlert: AnyAppAlert?
  
  var body: some View {
    NavigationStack {
      List {
        accountSection
        
        purchaseSection
        
        applicationSection
      }
      .navigationTitle("Settings")
      .sheet(isPresented: $showCreateAccountView, onDismiss: {
        setAnonymousAccountStatus()
      }, content: {
        CreateAccountView()
          .presentationDetents([.medium])
      })
      .onAppear {
        setAnonymousAccountStatus()
      }
      .showCustomAlert(alert: $showAlert)
    }
  }
  
  private var accountSection: some View {
    Section {
      if isAnonymousUser {
        Text("Save & back-up account")
          .rowFormatting()
          .anyButton(.highlight) {
            onCreateAccountPressed()
          }
          .removeListRowFormatting()
      } else {
        Text("Sign out")
          .rowFormatting()
          .anyButton(.highlight) {
            onSignOutPressed()
          }
          .removeListRowFormatting()
      }
      
      Text("Delete account")
        .foregroundStyle(.red)
        .rowFormatting()
        .anyButton(.highlight) {
          onDeleteAccountPressed()
        }
        .removeListRowFormatting()
    } header: {
      Text("Account")
    }
  }
  
  private var purchaseSection: some View {
    Section {
      HStack(spacing: 8) {
        Text("Account status: \(isPremium ? "PREMIUM" : "FREE")")
        Spacer(minLength: 0)
        if isPremium {
          Text("MANAGE")
            .badgeButton()
        }
      }
      .rowFormatting()
      .anyButton(.highlight) {
        
      }
      .disabled(!isPremium)
      .removeListRowFormatting()
    } header: {
      Text("Purchase")
    }
  }
  
  private var applicationSection: some View {
    Section {
      HStack(spacing: 8) {
        Text("Version")
        Spacer(minLength: 0)
        Text(Utilities.appVersion ?? "")
          .foregroundStyle(.secondary)
      }
      .rowFormatting()
      .removeListRowFormatting()
      
      HStack(spacing: 8) {
        Text("Build Number")
        Spacer(minLength: 0)
        Text(Utilities.buildNumber ?? "")
          .foregroundStyle(.secondary)
      }
      .rowFormatting()
      .removeListRowFormatting()
      
      Text("Contact us")
        .foregroundStyle(.blue)
        .rowFormatting()
        .anyButton(.highlight, action: {
          
        })
        .removeListRowFormatting()
    } header: {
      Text("Application")
    } footer: {
      Text("Created by Swiftful Thinking.\nLearn more at www.swiftful-thinking.com")
        .baselineOffset(6)
    }
  }
  
  private func setAnonymousAccountStatus() {
    isAnonymousUser = authManager.auth?.isAnonymous ?? true
  }
  
  private func onSignOutPressed() {
    Task {
      do {
        try authManager.signOut()
        userManager.signOut()
        await dismissScreen()
      } catch {
        showAlert = AnyAppAlert(error: error)
      }
    }
  }
  
  private func dismissScreen() async {
    dismiss()
    try? await Task.sleep(for: .seconds(0.5))
    appState.updateViewState(showTabBarView: false)
  }
  
  private func onDeleteAccountPressed() {
    showAlert = AnyAppAlert(
      title: "Delete Account?",
      subtitle: "This action is permanent and cannot be undone. Your data will be deleted from our server forever.",
      buttons: {
        AnyView(
          Button("Delete", role: .destructive, action: {
            onDeleteAccountConfirmed()
          })
        )
      }
    )
  }
  
  private func onDeleteAccountConfirmed() {
    Task {
      do {
        let uid = try authManager.getAuthId()
        async let deleteAuth: () = authManager.deleteAccount()
        async let deleteUser: () = userManager.deleteCurrentUser()
        async let deleteAvatars: () = avatarManager.removeAuthorIdFromAllUserAvatars(userId: uid)
        async let deleteChats: () = chatManager.deleteAllChatsForUser(userId: uid)
        
        let (_, _, _, _) = await (try deleteAuth, try deleteUser, try deleteAvatars, try deleteChats)
        
        await dismissScreen()
      } catch {
        showAlert = AnyAppAlert(error: error)
      }
    }
  }
  
  private func onCreateAccountPressed() {
    showCreateAccountView = true
  }
}

fileprivate extension View {
  func rowFormatting() -> some View {
    self
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(.vertical, 12)
      .padding(.horizontal, 16)
      .background(.background)
  }
}

#Preview("No auth") {
  SettingsView()
    .environment(UserManager(services: MockUserServices(user: nil)))
    .environment(AuthManager(service: MockAuthService(user: nil)))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(ChatManager(service: MockChatService()))
    .environment(AppState())
}

#Preview("Anonymous") {
  SettingsView()
    .environment(UserManager(services: MockUserServices(user: .mock)))
    .environment(AuthManager(service: MockAuthService(user: UserAuthInfo.mock(isAnonymous: true))))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(ChatManager(service: MockChatService()))
    .environment(AppState())
}

#Preview("Loged in") {
  SettingsView()
    .environment(UserManager(services: MockUserServices(user: .mock)))
    .environment(AuthManager(service: MockAuthService(user: UserAuthInfo.mock(isAnonymous: false))))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(ChatManager(service: MockChatService()))
    .environment(AppState())
}
