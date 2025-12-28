import SwiftUI

struct ReviewView: View {
    @EnvironmentObject var store: WordStore

    var body: some View {
        WordStudyView()
            .onAppear {
                store.reviewOnly = true
            }
            .onDisappear {
                store.reviewOnly = false
            }
    }
}

