import SwiftUI

@main
struct KnotbloomApp: App {
    @State private var app = AppModel.shared
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .onOpenURL { app.open($0) }
                .onChange(of: phase) { _, p in
                    if p == .active { Sound.shared.resumeIfNeeded(); app.refreshDay() }
                    if p == .background { app.persist() }
                }
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var app = app
        let fade = AnyTransition.asymmetric(insertion: app.enteringFromOpening ? .identity : .opacity, removal: .opacity)
        ZStack {
            switch app.screen {
            case .opening: OpeningView().transition(.opacity).zIndex(1)
            case .guide: GuideView().transition(fade)
            case .home: HomeView().transition(fade)
            case .world(let w): WorldView(worldID: w).transition(fade)
            case .play(let ref): PlayView(ref: ref).id(ref).transition(fade)
            case .gallery: GalleryView().transition(fade)
            case .daily: DailyView().transition(fade)
            case .zen: ZenView().transition(fade)
            }
        }
        .sheet(isPresented: $app.showSettings, onDismiss: app.settingsDismissed) {
            SettingsView().environment(app)
        }
        .statusBarHidden(true)
        .environment(\.locale, Locale(identifier: app.isChinese ? "zh-Hans" : "en"))
    }
}
