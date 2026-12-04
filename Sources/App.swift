import SwiftUI

@main
struct ForexAcademyApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .tint(Theme.accent)
        }
    }
}

struct RootView: View {
    @State private var user: String?
    @State private var loaded = false

    var body: some View {
        if let name = user {
            if loaded {
                MainView(name: name) {
                    user = nil
                    loaded = false
                }
            } else {
                WelcomeView(name: name) { loaded = true }
            }
        } else {
            LoginView { user = $0 }
        }
    }
}

struct Header: View {
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("FOREX ACADEMY").font(.title2.bold()).foregroundColor(Theme.gold)
            Text(subtitle).font(.caption).foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(LinearGradient(colors: [Theme.dark, Theme.accent], startPoint: .leading, endPoint: .trailing))
    }
}

struct BigButton: View {
    let title: String
    var color: Color = Theme.accent
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).bold()
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
}

struct LoginView: View {
    @EnvironmentObject var store: Store
    let onLogin: (String) -> Void
    @State private var username = ""
    @State private var password = ""
    @State private var message = ""

    var body: some View {
        VStack(spacing: 14) {
            Header(subtitle: "Sign in or register")
            Group {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
            }
            .textFieldStyle(.roundedBorder)
            .padding(.horizontal)
            VStack(spacing: 10) {
                BigButton(title: "Login") {
                    if let user = store.login(username, password) {
                        onLogin(user)
                    } else {
                        message = "Wrong username or password."
                    }
                }
                BigButton(title: "Register", color: Theme.dark) {
                    message = store.register(username, password)
                }
            }
            .padding(.horizontal)
            Text(message).font(.footnote).padding(.horizontal)
            Spacer()
        }
    }
}

struct WelcomeView: View {
    let name: String
    let done: () -> Void
    @State private var progress = 0
    private let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 20) {
            Header(subtitle: "Preparing your lessons")
            Spacer()
            Text("Welcome, \(name)!").font(.title.bold()).foregroundColor(Theme.dark)
            ProgressView(value: Double(progress), total: 100).padding(.horizontal, 30)
            Text("Loading... \(progress)%")
            Spacer()
        }
        .onReceive(timer) { _ in
            if progress < 100 {
                progress += 2
            } else {
                timer.upstream.connect().cancel()
                done()
            }
        }
    }
}

struct MainView: View {
    @EnvironmentObject var store: Store
    let name: String
    let logout: () -> Void

    var body: some View {
        TabView {
            LessonsView(name: name, logout: logout)
                .tabItem { Label("Lessons", systemImage: "book") }
            NavigationStack {
                QuizView(questions: store.course.questions)
                    .navigationTitle("Full Quiz")
            }
            .tabItem { Label("Quiz", systemImage: "checkmark.circle") }
            CalculatorView()
                .tabItem { Label("Pips", systemImage: "plusminus") }
            TradeView()
                .tabItem { Label("Trade", systemImage: "chart.xyaxis.line") }
        }
    }
}
