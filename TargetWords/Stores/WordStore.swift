import Foundation
import Combine

final class WordStore: ObservableObject {

    // MARK: - Published

    @Published var words: [Word] = []
    @Published var filterLevel: String = "ALL"
    @Published var reviewOnly: Bool = false

    private let saveKey = "WORD_STATUS"

    // MARK: - Init

    init() {
        loadWords()
        shuffleWords()
    }

    // MARK: - Base Filters

    private var levelFiltered: [Word] {
        words.filter {
            filterLevel == "ALL" || $0.level == filterLevel
        }
    }

    private var reviewFiltered: [Word] {
        levelFiltered.filter { $0.status < 2 }   // ❌・🔺のみ
    }

    // MARK: - Words for View

    var filteredWords: [Word] {
        let base = reviewOnly ? reviewFiltered : levelFiltered
        return base.sorted { $0.status < $1.status }
    }

    // MARK: - 学習タブ用 進捗

    var filteredTotal: Int {
        levelFiltered.count
    }

    var filteredUnknown: Int {
        levelFiltered.filter { $0.status == 0 }.count
    }

    var filteredWeak: Int {
        levelFiltered.filter { $0.status == 1 }.count
    }

    var filteredKnown: Int {
        levelFiltered.filter { $0.status == 2 }.count
    }

    // MARK: - 復習タブ用 進捗（★追加）

    var reviewTotal: Int {
        reviewFiltered.count
    }

    var reviewUnknown: Int {
        reviewFiltered.filter { $0.status == 0 }.count
    }

    var reviewWeak: Int {
        reviewFiltered.filter { $0.status == 1 }.count
    }

    // 復習完了判定
    var isReviewCompleted: Bool {
        reviewFiltered.isEmpty
    }

    // MARK: - Load / Save

    private func loadWords() {
        guard
            let url = Bundle.main.url(forResource: "target_words", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            var decoded = try? JSONDecoder().decode([Word].self, from: data)
        else { return }

        let saved = UserDefaults.standard.dictionary(forKey: saveKey) as? [String: Int] ?? [:]

        for i in decoded.indices {
            let key = String(decoded[i].id)
            if let s = saved[key] {
                decoded[i].status = s
            }
        }

        words = decoded
    }

    private func save() {
        var dict: [String: Int] = [:]
        for w in words {
            dict[String(w.id)] = w.status
        }
        UserDefaults.standard.set(dict, forKey: saveKey)
    }

    // MARK: - Update

    func updateStatus(word: Word, status: Int) {
        guard let index = words.firstIndex(where: { $0.id == word.id }) else { return }

        words[index].status = status
        save()

        if status > 0 {
            let w = words.remove(at: index)
            words.append(w)
        }
    }

    // MARK: - Utils

    func shuffleWords() {
        words.shuffle()
    }
}

