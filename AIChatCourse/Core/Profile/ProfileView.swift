//
//  ProfileView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ProfileView: View {
  @Environment(UserManager.self) private var userManager
  @Environment(AuthManager.self) private var authManager
  @Environment(AvatarManager.self) private var avatarManager
  
  @State private var showSettingView: Bool = false
  @State private var showCreateAvatarView: Bool = false
  @State private var currentUser: UserModel?
  @State private var myAvatars: [AvatarModel] = []
  @State private var isLoading: Bool = true
  @State private var showAlert: AnyAppAlert?
  
  @State private var path: [NavigationPathOption] = []
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
        myInfoSection
        
        myAvatarsSection
      }
      .listStyle(.plain)
      .navigationTitle("Profile")
      .navigationDestinationForCoreModul(path: $path)
      .showCustomAlert(alert: $showAlert)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          settingsButton
        }
      }
    }
    .sheet(isPresented: $showSettingView) {
      SettingsView()
    }
    .fullScreenCover(isPresented: $showCreateAvatarView, onDismiss: {
      Task {
        await loadData()
      }
    }, content: {
      CreateAvatarView()
    })
    .task {
      await loadData()
    }
  }
  
  private func loadData() async {
    self.currentUser = userManager.currentUser
    
    do {
      let uid = try authManager.getAuthId()
      myAvatars = try await avatarManager.getAvatarsForAuthor(userId: uid)
    } catch {
      print("Failed to fetch user avatars: \(error)")
    }
    
    isLoading = false
  }
  
  private var myInfoSection: some View {
    Section {
      ZStack {
        Circle()
          .fill(currentUser?.profileColorCalculated ?? .accent)
      }
      .frame(width: 100, height: 100)
      .frame(maxWidth: .infinity)
      .removeListRowFormatting()
      .listRowSeparator(.hidden)
    }
  }
  
  private var myAvatarsSection: some View {
    Section {
      if myAvatars.isEmpty {
        Group {
          if isLoading {
            ProgressView()
              .listRowSeparator(.hidden)
          } else {
            Text("Click + to create an avatar")
              .listRowSeparator(.hidden)
          }
        }
        .padding(50)
        .frame(maxWidth: .infinity)
        .font(.body)
        .foregroundStyle(.secondary)
      } else {
        ForEach(myAvatars.indices, id: \.self) { index in
          let avatar = myAvatars[index]
          CustomListCellView(
            imageName: avatar.profileImageName,
            title: avatar.name,
            subtitle: nil
          )
          .anyButton(.highlight, action: {
            onAvatarPressed(avatar: avatar)
          })
          .removeListRowFormatting()
          .removeFirstAndLastListRowSeparators(index: index, count: myAvatars.count)
        }
        .onDelete(perform: onDeleteAvatar)
      }
    } header: {
      HStack(spacing: 0) {
        Text("My avatars")
        Spacer()
        Image(systemName: "plus.circle.fill")
          .font(.title)
          .foregroundStyle(.accent)
          .anyButton {
            onNewAvatarButtonPressed()
          }
      }
    }
  }
  
  private var settingsButton: some View {
    Image(systemName: "gear")
      .font(.headline)
      .foregroundStyle(.accent)
      .anyButton {
        onSettingsButtonPressed()
      }
  }
  
  private func onSettingsButtonPressed() {
    showSettingView = true
  }
  
  private func onNewAvatarButtonPressed() {
    showCreateAvatarView = true
  }
  
  private func onDeleteAvatar(_ indexSet: IndexSet) {
    guard let index = indexSet.first else { return }
    let avatar = myAvatars[index]
    
    Task {
      do {
        try await avatarManager.removeAuthorIdFromAvatar(id: avatar.id)
        myAvatars.remove(atOffsets: indexSet)
      } catch {
        showAlert = AnyAppAlert(
          title: "Unable to delete avatar.",
          subtitle: "Please try again."
        )
      }
    }
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
  }
}

#Preview {
  ProfileView()
    .environment(UserManager(services: MockUserServices(user: .mock)))
    .environment(AuthManager(service: MockAuthService(user: .mock())))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(AppState())
}
