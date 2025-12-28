import SwiftUI
import AVFoundation

struct WordStudyView: View {

    @EnvironmentObject var store: WordStore
    @State private var index: Int = 0
    @State private var showMeaning: Bool = false

    private let synthesizer = AVSpeechSynthesizer()

    var body: some View {
        let words = store.filteredWords
        let total = words.count
        let safeIndex = total == 0 ? 0 : index % total
        let current = total == 0 ? 0 : safeIndex + 1

        VStack(spacing: 24) {
            Spacer()

            if words.isEmpty {
                Text("単語がありません")
                    .foregroundColor(.secondary)
            } else {
                let word = words[safeIndex]

                // 単語カード
                VStack(spacing: 16) {
                    Text(word.word)
                        .font(.system(size: 44, weight: .bold))

                    if showMeaning {
                        Text(word.meaning)
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Button(showMeaning ? "意味を隠す" : "意味を見る") {
                        showMeaning.toggle()
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.secondarySystemBackground))
                )
                .shadow(radius: 5)

                // 評価ボタン
                HStack(spacing: 40) {
                    statusButton("❌", .red) {
                        next(word: word, status: 0)
                    }
                    statusButton("🔺", .orange) {
                        next(word: word, status: 1)
                    }
                    statusButton("⭕️", .green) {
                        next(word: word, status: 2)
                    }
                }

                // 発音ボタン
                Button {
                    speak(word.word)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .padding()
                        .background(Color.blue.opacity(0.15))
                        .clipShape(Circle())
                }
            }

            Spacer()

            // ===== 進捗UI =====
            VStack(spacing: 6) {
                Text("\(store.filterLevel) レベル")
                    .font(.caption)
                    .foregroundColor(.secondary)

                ProgressView(value: Double(current), total: Double(max(total, 1)))
                    .progressViewStyle(.linear)

                Text("\(current) / \(total)")
                    .font(.footnote)

                Text("未 \(store.filteredUnknown) / △ \(store.filteredWeak) / ○ \(store.filteredKnown)")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .background(
                Capsule()
                    .fill(Color(.secondarySystemBackground))
            )
        }
        .padding()
        // フィルタ変更時に安全にリセット
        .onChange(of: store.filterLevel) { _, _ in
            reset()
        }
    }

    // MARK: - Logic

    private func next(word: Word, status: Int) {
        store.updateStatus(word: word, status: status)
        showMeaning = false
        index += 1
    }

    private func reset() {
        index = 0
        showMeaning = false
    }

    private func speak(_ text: String) {
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(u)
    }

    private func statusButton(
        _ label: String,
        _ color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 28))
                .frame(width: 64, height: 64)
                .background(color.opacity(0.15))
                .foregroundColor(color)
                .clipShape(Circle())
        }
    }
}

