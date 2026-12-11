import AppIntents
import SwiftUI

@main
struct iRelocApp: App {
    @ObservedObject private var viewModel = iRelocViewModel.shared

    init() {
        iRelocAppShortcuts.updateAppShortcutParameters()
        iRelocViewModel.applyLayoutDirection(isRTL: iRelocViewModel.shared.appLanguage.isRTL)
    }

    var body: some Scene {
        let isRTL = viewModel.appLanguage.isRTL
        WindowGroup {
            ContentView(viewModel: viewModel)
                .id(isRTL)
                .tint(iRelocTheme.accent)
                .preferredColorScheme(viewModel.appearanceMode.colorScheme)
                .environment(\.locale, viewModel.appLanguage.locale)
                .environment(\.layoutDirection, isRTL ? .rightToLeft : .leftToRight)
                .onAppear {
                    iRelocViewModel.applyLayoutDirection(isRTL: isRTL)
                }
                .onOpenURL { url in
                    viewModel.handleIncomingURL(url)
                }
        }
    }
}

struct ContentView: View {
    @ObservedObject var viewModel: iRelocViewModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        MapPickerView(viewModel: viewModel)
            .onAppear {
                viewModel.processPendingInboxFiles()
            }
            .task {
                viewModel.processPendingInboxFiles()
            }
        .irelocOnChange(of: scenePhase) { phase in
            if phase == .active {
                viewModel.processPendingInboxFiles()
            }
        }
        .alert(L10n.tr("common.alert.title"), isPresented: Binding(
            get: { viewModel.alertMessage != nil },
            set: { if !$0 { viewModel.alertMessage = nil } }
        )) {
            Button(L10n.tr("common.ok"), role: .cancel) {
                viewModel.alertMessage = nil
            }
        } message: {
            Text(viewModel.alertMessage ?? "")
        }
    }
}
