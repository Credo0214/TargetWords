import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var store: WordStore
    @AppStorage("isDarkMode") private var isDarkMode = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // 表示設定
                    settingCard(title: "表示") {
                        Toggle(isOn: $isDarkMode) {
                            Label("ダークモード", systemImage: "moon.fill")
                        }
                        .onChange(of: isDarkMode) {
                            updateAppearance()
                        }
                    }

                    // 学習設定
                    settingCard(title: "学習レベル") {
                        Picker("", selection: $store.filterLevel) {
                            Text("ALL").tag("ALL")
                            Text("1200").tag("1200")
                            Text("1900").tag("1900")
                        }
                        .pickerStyle(.segmented)

                        Text("表示・学習する単語レベルを切り替えます")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }

                    // 統計表示
                    settingCard(title: "現在の進捗") {
                        progressRow(label: "未学習", value: store.filteredUnknown, color: .red)
                        progressRow(label: "あいまい", value: store.filteredWeak, color: .orange)
                        progressRow(label: "理解済み", value: store.filteredKnown, color: .green)
                        Divider()
                        progressRow(label: "合計", value: store.filteredTotal, color: .primary)
                    }
                }
                .padding()
            }
            .navigationTitle("設定")
            .onAppear {
                updateAppearance()
            }
        }
    }

    // MARK: - UI Components

    private func settingCard<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
        )
    }

    private func progressRow(
        label: String,
        value: Int,
        color: Color
    ) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text("\(value)")
                .foregroundColor(color)
                .bold()
        }
        .font(.body)
    }

    // MARK: - Appearance

    private func updateAppearance() {
        guard
            let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window = scene.windows.first
        else { return }

        window.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
    }
}

