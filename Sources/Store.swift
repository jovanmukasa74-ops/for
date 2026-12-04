import SwiftUI
import CryptoKit

struct Lesson: Codable, Identifiable {
    let id: Int
    let title: String
    let content: String
}

struct Question: Codable, Identifiable {
    let id: Int
    let lessonId: Int
    let question: String
    let a: String
    let b: String
    let c: String
    let answer: String
}

struct Course: Codable {
    let lessons: [Lesson]
    let questions: [Question]
}

struct Trade: Codable, Identifiable {
    var id = UUID()
    let direction: String
    let lots: Double
    let entry: Int
    let exit: Int
    let profit: Double
    let date: Date
}

enum Theme {
    static let dark = Color(red: 16/255, green: 32/255, blue: 56/255)
    static let accent = Color(red: 0, green: 122/255, blue: 204/255)
    static let gold = Color(red: 241/255, green: 196/255, blue: 15/255)
    static let green = Color(red: 39/255, green: 174/255, blue: 96/255)
    static let red = Color(red: 192/255, green: 57/255, blue: 43/255)
}

// All data stays on the phone. Nothing uses the internet.
final class Store: ObservableObject {
    let course: Course
    @Published var users: [String: String]
    @Published var trades: [Trade]

    init() {
        if let url = Bundle.main.url(forResource: "data", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let loaded = try? JSONDecoder().decode(Course.self, from: data) {
            course = loaded
        } else {
            course = Course(lessons: [], questions: [])
        }
        users = UserDefaults.standard.dictionary(forKey: "users") as? [String: String] ?? [:]
        if let saved = UserDefaults.standard.data(forKey: "trades"),
           let list = try? JSONDecoder().decode([Trade].self, from: saved) {
            trades = list
        } else {
            trades = []
        }
    }

    private func hash(_ user: String, _ password: String) -> String {
        let digest = SHA256.hash(data: Data((user + ":" + password).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    func register(_ name: String, _ password: String) -> String {
        let user = name.trimmingCharacters(in: .whitespaces).lowercased()
        if user.count < 3 || password.count < 6 {
            return "Username needs 3 or more characters and password 6 or more."
        }
        if users[user] != nil { return "That username is already taken." }
        users[user] = hash(user, password)
        UserDefaults.standard.set(users, forKey: "users")
        return "Account created. Now tap Login."
    }

    func login(_ name: String, _ password: String) -> String? {
        let user = name.trimmingCharacters(in: .whitespaces).lowercased()
        return users[user] == hash(user, password) ? user : nil
    }

    var balance: Double {
        10000 + trades.reduce(0) { $0 + $1.profit }
    }

    func add(_ trade: Trade) {
        trades.insert(trade, at: 0)
        if let data = try? JSONEncoder().encode(trades) {
            UserDefaults.standard.set(data, forKey: "trades")
        }
    }
}
