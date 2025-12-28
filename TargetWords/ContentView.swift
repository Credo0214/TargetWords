import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WordStudyView()
                .tabItem {
                    Label("学習", systemImage: "book.fill")
                }

            ReviewView()
                .tabItem {
                    Label("復習", systemImage: "arrow.triangle.2.circlepath")
                }

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape.fill")
                }
        }
    }
}

