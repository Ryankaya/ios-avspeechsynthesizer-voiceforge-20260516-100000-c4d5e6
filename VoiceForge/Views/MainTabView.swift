import SwiftUI

struct MainTabView: View {
    @StateObject private var libraryVM = LibraryViewModel()
    @StateObject private var voicesVM = VoicesViewModel()

    var body: some View {
        TabView {
            ComposeView(libraryVM: libraryVM)
                .tabItem { Label("Compose", systemImage: "mic.fill") }

            VoicesView(viewModel: voicesVM)
                .tabItem { Label("Voices", systemImage: "person.wave.2.fill") }

            LibraryView(viewModel: libraryVM)
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
        }
        .tint(.purple)
    }
}
