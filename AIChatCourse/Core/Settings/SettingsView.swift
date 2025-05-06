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
  
  @State private var isPremium: Bool = false
  @State private var isAnonymousUser: Bool = true
  @State private var showCreateAccountView: Bool = false
  
  var body: some View {
    NavigationStack {
      List {
        accountSection
        
        purchaseSection
        
        applicationSection
      }
      .navigationTitle("Settings")
      .sheet(isPresented: $showCreateAccountView) {
        CreateAccountView()
          .presentationDetents([.medium])
      }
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
  
  private func onSignOutPressed() {
    // do some logic to sign user out of app!
    dismiss()
    
    Task {
      try? await Task.sleep(for: .seconds(0.5))
      appState.updateViewState(showTabBarView: false)
    }
  }
  
  private func onCreateAccountPressed() {
    showCreateAccountView = true
  }
}

#Preview {
  SettingsView()
    .environment(AppState())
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
