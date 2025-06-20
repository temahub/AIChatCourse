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
  @Environment(LogManager.self) private var logManager
  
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
      .screenAppearAnalytics(name: "ProfileView")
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
    logManager.trackEvent(event: Event.loadAvatarsStart)
    
    do {
      let uid = try authManager.getAuthId()
      myAvatars = try await avatarManager.getAvatarsForAuthor(userId: uid)
      logManager.trackEvent(event: Event.loadAvatarsSuccess(count: myAvatars.count))
    } catch {
      logManager.trackEvent(event: Event.loadAvatarsFail(error: error))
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
    logManager.trackEvent(event: Event.settingsPressed)
  }
  
  private func onNewAvatarButtonPressed() {
    showCreateAvatarView = true
    logManager.trackEvent(event: Event.newAvatarPressed)
  }
  
  private func onDeleteAvatar(_ indexSet: IndexSet) {
    guard let index = indexSet.first else { return }
    let avatar = myAvatars[index]
    logManager.trackEvent(event: Event.deleteAvatarStart(avatar: avatar))
    
    Task {
      do {
        try await avatarManager.removeAuthorIdFromAvatar(id: avatar.id)
        myAvatars.remove(atOffsets: indexSet)
        logManager.trackEvent(event: Event.deleteAvatarSuccess(avatar: avatar))
      } catch {
        showAlert = AnyAppAlert(
          title: "Unable to delete avatar.",
          subtitle: "Please try again."
        )
        logManager.trackEvent(event: Event.deleteAvatarFail(error: error))
      }
    }
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
    logManager.trackEvent(event: Event.avatarPressed(avatar: avatar))
  }
}

private extension ProfileView {
  private enum Event: LoggableEvent {
    case loadAvatarsStart
    case loadAvatarsSuccess(count: Int)
    case loadAvatarsFail(error: Error)
    
    case settingsPressed
    case newAvatarPressed
    case avatarPressed(avatar: AvatarModel)
    
    case deleteAvatarStart(avatar: AvatarModel)
    case deleteAvatarSuccess(avatar: AvatarModel)
    case deleteAvatarFail(error: Error)
    
    var eventName: String {
      switch self {
      case .loadAvatarsStart:       return "ProfileView_LoadAvatars_Start"
      case .loadAvatarsSuccess:     return "ProfileView_LoadAvatars_Success"
      case .loadAvatarsFail:        return "ProfileView_LoadAvatars_Fail"
      
      case .settingsPressed:        return "ProfileView_Settings_Pressed"
      case .newAvatarPressed:       return "ProfileView_NewAvatar_Pressed"
      case .avatarPressed:          return "ProfileView_Avatar_Pressed"
      
      case .deleteAvatarStart:      return "ProfileView_DeleteAvatar_Start"
      case .deleteAvatarSuccess:    return "ProfileView_DeleteAvatar_Success"
      case .deleteAvatarFail:       return "ProfileView_DeleteAvatar_Fail"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .loadAvatarsSuccess(count: let count):
        return ["avatars_count": count]
      case .loadAvatarsFail(error: let error), .deleteAvatarFail(error: let error):
        return error.eventParameters
      case .avatarPressed(avatar: let avatar), .deleteAvatarStart(avatar: let avatar), .deleteAvatarSuccess(avatar: let avatar):
        return avatar.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .loadAvatarsFail, .deleteAvatarFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}

#Preview {
  ProfileView()
    .environment(UserManager(services: MockUserServices(user: .mock)))
    .environment(AuthManager(service: MockAuthService(user: .mock())))
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(AppState())
    .previewEnvironment()
}
