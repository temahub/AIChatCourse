//
//  ExploreVIew.swift
//  AIChatCourse
//
//  Created by Artyom Jalilov on 25/4/25.
//

import SwiftUI

struct ExploreVIew: View {
  @Environment(AvatarManager.self) private var avatarManager
  @Environment(LogManager.self) private var logManager
  @Environment(PushManager.self) private var pushManager
  @Environment(AuthManager.self) private var authManager
  @Environment(ABTestManager.self) private var abTestManager
  
  @State private var categories: [CharacterOption] = CharacterOption.allCases
  
  @State private var featuredAvatars: [AvatarModel] = []
  @State private var popularAvatars: [AvatarModel] = []
  @State private var isLoadingFeatured: Bool = true
  @State private var isLoadingPopular: Bool = true
  
  @State private var path: [NavigationPathOption] = []
  @State private var showDevSettings: Bool = false
  @State private var showNotificationButton: Bool = false
  @State private var showPushNotificationModal: Bool = false
  @State private var showCreateAccountView: Bool = false
  
  private var showDevSettingsButton: Bool {
    #if DEV || MOCK
    return true
    #else
    return false
    #endif
  }
  
  var body: some View {
    NavigationStack(path: $path) {
      List {
        if featuredAvatars.isEmpty && popularAvatars.isEmpty {
          ZStack {
            if isLoadingFeatured || isLoadingPopular {
              loadingIndicator
            } else {
              errorMessageView
            }
          }
          .removeListRowFormatting()
          .listRowSeparator(.hidden)
        }
        
        if !popularAvatars.isEmpty {
          if abTestManager.activeTests.categoryRowTest == .top {
            categorySection
          }
        }
        
        if !featuredAvatars.isEmpty {
          featuredSection
        }
        if !popularAvatars.isEmpty {
          if abTestManager.activeTests.categoryRowTest == .original {
            categorySection
          }
          popularSection
        }
      }
      .buttonStyle(BorderlessButtonStyle())
      .navigationTitle("Explore")
      .screenAppearAnalytics(name: "ExploreView")
      .toolbar(content: {
        ToolbarItem(placement: .topBarLeading) {
          if showDevSettingsButton {
            devSettingsButton
          }
        }
        ToolbarItem(placement: .topBarTrailing) {
          if showNotificationButton {
            pushNotificationButton
          }
        }
      })
      .sheet(isPresented: $showDevSettings, content: {
        DevSettingsView()
      })
      .sheet(isPresented: $showCreateAccountView, content: {
        CreateAccountView()
          .presentationDetents([.medium])
      })
      .listStyle(.plain)
      .navigationDestinationForCoreModul(path: $path)
      .showModal(showModal: $showPushNotificationModal, content: {
        pushNotificationModal
      })
      .task {
        await loadFeaturedAvatars()
      }
      .task {
        await loadPopularAvatars()
      }
      .task {
        await handleShowPushNotificationButton()
      }
      .onFirstAppear {
        schedulePushNotifications()
        showCreateAccountScreenIfNeeded()
      }
      .onOpenURL { url in
        handleDeepLink(url: url)
      }
    }
  }
  
  private func handleDeepLink(url: URL) {
    logManager.trackEvent(event: Event.deepLinkStart)
    
    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
          let queryItems = components.queryItems else {
      // no query items
      logManager.trackEvent(event: Event.deepLinkNoQueryItems)
      return
    }
    
    for queryItem in queryItems {
      if queryItem.name == "category", let value = queryItem.value,
      let category = CharacterOption(rawValue: value) {
        let imageName = popularAvatars.first(where: { $0.characterOption == category })?.profileImageName ?? Constants.randomImage
        onCategoryPressed(category: category, imageName: imageName)
        logManager.trackEvent(event: Event.deepLinkCategory(category: category))
        return
      }
      print(queryItem.name)
    }
    
    logManager.trackEvent(event: Event.deepLinkUnknown)
  }
  
  private func schedulePushNotifications() {
    pushManager.schedulePushNotificationsForTheNextWeek()
  }
  
  private func showCreateAccountScreenIfNeeded() {
    Task {
      try? await Task.sleep(for: .seconds(2))
      
      // If user doesn't already have an account (anonymous)
      // If the user in our AB tests
      guard authManager.auth?.isAnonymous == true && abTestManager.activeTests.createAccountTest == true else {
        return
      }
        
      showCreateAccountView = true
    }
  }
  
  private func handleShowPushNotificationButton() async {
    showNotificationButton = await pushManager.canRequestAuthorization()
  }
  
  private var devSettingsButton: some View {
    Text("DEV 🤫")
      .badgeButton()
      .anyButton(.press) {
        onDevSettingsPressed()
      }
  }
  
  private var pushNotificationButton: some View {
    Image(systemName: "bell.fill")
      .font(.headline)
      .padding(4)
      .foregroundStyle(.accent)
      .tappableBackground()
      .anyButton {
        pushNotificationButtonPressed()
      }
  }
  
  private func onDevSettingsPressed() {
    showDevSettings = true
    logManager.trackEvent(event: Event.devSettingsPressed)
  }
  
  private var pushNotificationModal: some View {
    CustomModalView(
      title: "Enable push notifications?",
      subtitle: "We'll send you reminders and updates!",
      primaryButtonTitle: "Enable",
      primaryButtonAction: {
        onEnablePushNotificationsPressed()
      },
      secondaryButtonTitle: "Cancel",
      secondaryButtonAction: {
        onCancelPushNotificationsPressed()
      })
  }
  
  private func pushNotificationButtonPressed() {
    showPushNotificationModal = true
    logManager.trackEvent(event: Event.pushNotifsStart)
  }
  
  private func onEnablePushNotificationsPressed() {
    showPushNotificationModal = false
    
    Task {
      let isAuthorized = try await pushManager.requestAuthorization()
      logManager.trackEvent(event: Event.pushNotifsEnable(isAuthorized: isAuthorized))
      
      await handleShowPushNotificationButton()
    }
  }
  
  private func onCancelPushNotificationsPressed() {
    showPushNotificationModal = false
    logManager.trackEvent(event: Event.pushNotifsCancel)
  }
  
  private var loadingIndicator: some View {
    ProgressView()
      .padding(40)
      .frame(maxWidth: .infinity)
      .removeListRowFormatting()
      .listRowSeparator(.hidden)
  }
  
  private var errorMessageView: some View {
    VStack(alignment: .center, spacing: 8) {
      Text("Error")
        .font(.headline)
      Text("Please check your Internet connection and try again.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
      Button("Try again") {
        onTryAgainPressed()
      }
      .foregroundStyle(.background)
      .padding(10)
      .background(.blue.gradient)
      .clipShape(Capsule())
      .zIndex(5)
    }
    .frame(maxWidth: .infinity)
    .multilineTextAlignment(.center)
    .padding(40)
  }
  
  private var featuredSection: some View {
    Section {
      CarouselView(items: featuredAvatars) { avatar in
        HeroCellView(
          title: avatar.name,
          subTitle: avatar.characterDescription,
          imageName: avatar.profileImageName
        )
        .anyButton(.press) {
          onAvatarPressed(avatar: avatar)
        }
      }
      .wrapForListStability()
      .removeListRowFormatting()
    } header: {
      Text("Featured")
        .font(.title2)
        .fontWeight(.bold)
    }
    .listRowSeparator(.hidden)
  }
  
  private var categorySection: some View {
    Section {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(categories, id: \.self) { category in
            if let imageName = popularAvatars.last(where: { $0.characterOption == category })?.profileImageName {
              CategoryCellView(
                title: category.plural.capitalized,
                imageName: imageName
              )
              .anyButton(.press) {
                onCategoryPressed(category: category, imageName: imageName)
              }
            }
          }
        }
        .scrollTargetLayout()
      }
      .frame(height: 140)
      .scrollTargetBehavior(.viewAligned)
      .wrapForListStability()
      .removeListRowFormatting()
    } header: {
      Text("Categories")
        .font(.title2)
        .fontWeight(.bold)
    }
    .listRowSeparator(.hidden)
  }
  
  private var popularSection: some View {
    Section {
      ForEach(popularAvatars.indices, id: \.self) { index in
        let avatar = popularAvatars[index]
        CustomListCellView(
          imageName: avatar.profileImageName,
          title: avatar.name,
          subtitle: avatar.characterDescription
        )
        .anyButton(.highlight, action: {
          onAvatarPressed(avatar: avatar)
        })
        .removeListRowFormatting()
        // Hide the top divider for the first row.
        .listRowSeparator(index == 0 ? .hidden : .automatic, edges: .top)
        // Hide the bottom divider for the last row.
        .listRowSeparator(index == popularAvatars.count - 1 ? .hidden : .automatic, edges: .bottom)
      }
    } header: {
      Text("Popular")
        .font(.title2)
        .fontWeight(.bold)
    }
  }
  
  private func onTryAgainPressed() {
    isLoadingFeatured = true
    isLoadingPopular = true
    logManager.trackEvent(event: Event.tryAgainPressed)
    
    Task {
      await loadFeaturedAvatars()
    }
    Task {
      await loadPopularAvatars()
    }
  }
  
  private func onAvatarPressed(avatar: AvatarModel) {
    path.append(.chat(avatarId: avatar.id, chat: nil))
    logManager.trackEvent(event: Event.avatarPressed(avatar: avatar))
  }
  
  private func onCategoryPressed(category: CharacterOption, imageName: String) {
    path.append(.category(category: category, imageName: imageName))
    logManager.trackEvent(event: Event.categoryPressed(category: category))
  }
  
  private func loadFeaturedAvatars() async {
    // if already loaded, no need to fetch again
    guard featuredAvatars.isEmpty else { return }
    logManager.trackEvent(event: Event.loadFeaturedAvatarsStart)
    
    do {
      featuredAvatars = try await avatarManager.getFeaturedAvatars()
      logManager.trackEvent(event: Event.loadFeaturedAvatarsSuccess(count: featuredAvatars.count))
    } catch {
      logManager.trackEvent(event: Event.loadFeaturedAvatarsFail(error: error))
    }
    
    isLoadingFeatured = false
  }
  
  private func loadPopularAvatars() async {
    // if already loaded, no need to fetch again
    guard popularAvatars.isEmpty else { return }
    logManager.trackEvent(event: Event.loadPopularAvatarsStart)
    
    do {
      popularAvatars = try await avatarManager.getPopularAvatars()
      logManager.trackEvent(event: Event.loadPopularAvatarsSuccess(count: popularAvatars.count))
    } catch {
      logManager.trackEvent(event: Event.loadPopularAvatarsFail(error: error))
    }
    
    isLoadingPopular = false
  }
}

private extension ExploreVIew {
  private enum Event: LoggableEvent {
    case devSettingsPressed
    case tryAgainPressed
    case avatarPressed(avatar: AvatarModel)
    case categoryPressed(category: CharacterOption)
    case pushNotifsStart
    case pushNotifsEnable(isAuthorized: Bool)
    case pushNotifsCancel
    
    case loadFeaturedAvatarsStart
    case loadFeaturedAvatarsSuccess(count: Int)
    case loadFeaturedAvatarsFail(error: Error)
    
    case loadPopularAvatarsStart
    case loadPopularAvatarsSuccess(count: Int)
    case loadPopularAvatarsFail(error: Error)
    
    case deepLinkStart
    case deepLinkNoQueryItems
    case deepLinkCategory(category: CharacterOption)
    case deepLinkUnknown
    
    var eventName: String {
      switch self {
      case .devSettingsPressed:           return "ExploreView_DevSettings_Pressed"
      case .tryAgainPressed:              return "ExploreView_TryAgain_Pressed"
      case .avatarPressed:                return "ExploreView_Avatar_Pressed"
      case .categoryPressed:              return "ExploreView_Category_Pressed"
      case .pushNotifsStart:              return "ExploreView_PushNotifs_Start"
      case .pushNotifsEnable:             return "ExploreView_PushNotifs_Enable"
      case .pushNotifsCancel:             return "ExploreView_PushNotifs_Cancel"
      
      case .loadFeaturedAvatarsStart:     return "ExploreView_FeaturedAvatars_Start"
      case .loadFeaturedAvatarsSuccess:   return "ExploreView_FeaturedAvatars_Success"
      case .loadFeaturedAvatarsFail:      return "ExploreView_FeaturedAvatars_Fail"
      
      case .loadPopularAvatarsStart:      return "ExploreView_PopularAvatars_Start"
      case .loadPopularAvatarsSuccess:    return "ExploreView_PopularAvatars_Success"
      case .loadPopularAvatarsFail:       return "ExploreView_PopularAvatars_Fail"
        
      case .deepLinkStart:                return "ExploreView_DeepLink_Start"
      case .deepLinkNoQueryItems:         return "ExploreView_DeepLink_NoQueryItems"
      case .deepLinkCategory:             return "ExploreView_DeepLink_Category"
      case .deepLinkUnknown:              return "ExploreView_DeepLink_Unknown"
      }
    }
    
    var parameters: [String: Any]? {
      switch self {
      case .avatarPressed(avatar: let avatar):
        return avatar.eventParameters
      case .categoryPressed(category: let category), .deepLinkCategory(category: let category):
        return ["category": category.rawValue]
      case .loadFeaturedAvatarsSuccess(count: let count), .loadPopularAvatarsSuccess(count: let count):
        return ["avatars_count": count]
      case .pushNotifsEnable(isAuthorized: let isAuthorized):
        return ["is_authorized": isAuthorized]
      case .loadFeaturedAvatarsFail(error: let error), .loadPopularAvatarsFail(error: let error):
        return error.eventParameters
      default:
        return nil
      }
    }
    
    var type: LogType {
      switch self {
      case .loadFeaturedAvatarsFail, .loadPopularAvatarsFail, .deepLinkUnknown:
        return .severe
      default:
        return .analytic
      }
    }
  }
}

#Preview("Has data") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService()))
    .previewEnvironment()
}

#Preview("Has data w/ Create Acc Test") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService()))
    .environment(AuthManager(service: MockAuthService(user: .mock(isAnonymous: true))))
    .environment(ABTestManager(service: MockABTestService(createAccountTest: true)))
    .previewEnvironment()
}

#Preview("No data") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService(avatars: [], delay: 2.0)))
    .previewEnvironment()
}

#Preview("Slow loading") {
  ExploreVIew()
    .environment(AvatarManager(remote: MockAvatarService(delay: 10)))
    .previewEnvironment()
}

#Preview("CategoryRowTest: original") {
  ExploreVIew()
    .environment(ABTestManager(service: MockABTestService(categoryRowTest: .original)))
    .previewEnvironment()
}

#Preview("CategoryRowTest: top") {
  ExploreVIew()
    .environment(ABTestManager(service: MockABTestService(categoryRowTest: .top)))
    .previewEnvironment()
}

#Preview("CategoryRowTest: hidden") {
  ExploreVIew()
    .environment(ABTestManager(service: MockABTestService(categoryRowTest: .hidden)))
    .previewEnvironment()
}
