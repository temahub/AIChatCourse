//
//  CategoryListView.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 10/5/25.
//

import SwiftUI

struct CategoryListView: View {
  @Environment(AvatarManager.self) private var avatarManager
  @Environment(LogManager.self) private var logManager
  
  @Binding var path: [NavigationPathOption]
  var category: CharacterOption = .alien
  var imageName: String = Constants.randomImage
  @State private var avatars: [AvatarModel] = []
  @State private var isLoading: Bool = true
  
  @State private var showAlert: AnyAppAlert?
  
  var body: some View {
    List {
      CategoryCellView(
        title: category.plural.capitalized,
        imageName: imageName,
        font: .largeTitle,
        cornerRadius: 0
      )
      .removeListRowFormatting()
      
      if isLoading {
        ProgressView()
          .padding(40)
          .frame(maxWidth: .infinity)
          .listRowSeparator(.hidden)
          .removeListRowFormatting()
      } else if avatars.isEmpty {
        Text("No avatars found 🙅‍♂️")
          .frame(maxWidth: .infinity)
          .listRowSeparator(.hidden)
          .removeListRowFormatting()
          .foregroundStyle(.secondary)
          .padding(.vertical, 60)
      } else {
        ForEach(avatars) { avatar in
          CustomListCellView(
            imageName: avatar.profileImageName,
            title: avatar.name,
            subtitle: avatar.characterDescription
          )
          .anyButton(.highlight, action: {
            onAvatarPressed(avatar: avatar)
          })
          .removeListRowFormatting()
        }
      }
    }
    .screenAppearAnalytics(name: "CategoryListView")
    .showCustomAlert(alert: $showAlert)
    .ignoresSafeArea()
    .listStyle(.plain)
    .task {
      await loadAvatars()
    }
  }
  
  private func loadAvatars() async {
    logManager.trackEvent(event: Event.loadAvatarsStart)
    do {
      avatars = try await avatarManager.getAvatarsForCategory(category: category)
      logManager.trackEvent(event: Event.loadAvatarsSuccess)
    } catch {
      logManager.trackEvent(event: Event.loadAvatarsFail(error: error))
      showAlert = AnyAppAlert(error: error)
    }
    
    isLoading = false
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
    logManager.trackEvent(event: Event.avatarPressed(avatar: avatar))
  }
}

extension CategoryListView {
  private enum Event: LoggableEvent {
    case loadAvatarsStart
    case loadAvatarsSuccess
    case loadAvatarsFail(error: Error)
    
    case avatarPressed(avatar: AvatarModel)
    
    var eventName: String {
      switch self {
      case .loadAvatarsStart:
        return "CategoryListView_LoadAvatars_Start"
      case .loadAvatarsSuccess:
        return "CategoryListView_LoadAvatars_Success"
      case .loadAvatarsFail:
        return "CategoryListView_LoadAvatars_Fail"
      case .avatarPressed:
        return "CategoryListView_AvatarPressed"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .loadAvatarsFail(error: let error):
        return error.eventParameters
      case .avatarPressed(avatar: let avatar):
        return avatar.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .loadAvatarsFail:
        return .severe
      default:
        return .analytic
      }
    }
  }
}

#Preview("Has data") {
  CategoryListView(path: .constant([]))
    .environment(AvatarManager(remote: MockAvatarService()))
    .previewEnvironment()
}

#Preview("No data") {
  CategoryListView(path: .constant([]))
    .environment(AvatarManager(remote: MockAvatarService(avatars: [])))
    .previewEnvironment()
}

#Preview("Slow loading") {
  CategoryListView(path: .constant([]))
    .environment(AvatarManager(remote: MockAvatarService(delay: 10)))
    .previewEnvironment()
}

#Preview("Error loading") {
  CategoryListView(path: .constant([]))
    .environment(AvatarManager(remote: MockAvatarService(delay: 5, showError: true)))
    .previewEnvironment()
}
