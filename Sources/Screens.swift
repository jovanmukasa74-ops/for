import SwiftUI
import Charts

struct LessonsView: View {
    @EnvironmentObject var store: Store
    let name: String
    let logout: () -> Void
    @State private var level = "All"
    private let levels = ["All", "Beginner", "Intermediate", "Advanced", "Expert"]

    private var shown: [Lesson] {
        level == "All" ? store.course.lessons : store.course.lessons.filter { $0.title.contains(level + ":") }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Header(subtitle: "Signed in as \(name)")
                Picker("Level", selection: $level) {
                    ForEach(levels, id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
                List(shown) { lesson in
                    NavigationLink(lesson.title) { LessonView(lesson: lesson) }
                }
                .listStyle(.plain)
                Button("Log out", action: logout).padding(8)
            }
        }
    }
}

struct LessonView: View {
    @EnvironmentObject var store: Store
    let lesson: Lesson

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(lesson.title).font(.title2.bold()).foregroundColor(Theme.dark)
                Text(lesson.content).font(.body)
                NavigationLink("Take Quiz for This Lesson") {
                    QuizView(questions: store.course.questions.filter { $0.lessonId == lesson.id })
                        .navigationTitle("Lesson Quiz")
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}

struct QuizView: View {
    let questions: [Question]
    @State private var index = 0
    @State private var score = 0
    @State private var picked: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if index < questions.count {
                    let q = questions[index]
                    Text("Question \(index + 1) of \(questions.count)").font(.caption)
                    Text(q.question).font(.headline).multilineTextAlignment(.center)
                    ForEach([("A", q.a), ("B", q.b), ("C", q.c)], id: \.0) { letter, text in
                        BigButton(title: text, color: color(letter, q)) {
                            if picked == nil {
                                picked = letter
                                if letter == q.answer { score += 1 }
                            }
                        }
                    }
                    if let choice = picked {
                        Text(choice == q.answer ? "Correct!" : "Wrong. The right answer is in green.")
                        BigButton(title: "Next") {
                            index += 1
                            picked = nil
                        }
                    }
                } else {
                    Text("Finished! Score: \(score) / \(questions.count)").font(.title2.bold())
                    BigButton(title: "Try Again") {
                        index = 0
                        score = 0
                        picked = nil
                    }
                }
            }
            .padding()
        }
    }

    private func color(_ letter: String, _ q: Question) -> Color {
        guard let choice = picked else { return Theme.dark }
        if letter == q.answer { return Theme.green }
        return letter == choice ? Theme.red : Theme.dark
    }
}

struct CalculatorView: View {
    @State private var pips = 20
    @State private var microLots = 10

    var body: some View {
        VStack(spacing: 0) {
            Header(subtitle: "Pip Calculator (EUR/USD)")
            Form {
                Stepper("Pips: \(pips)", value: $pips, in: 0...10000)
                Stepper("Lots: \(String(format: "%.2f", Double(microLots) / 100))", value: $microLots, in: 1...1000)
                Text("Value: $\(String(format: "%.2f", Double(pips * microLots) / 10))").font(.title2.bold())
            }
        }
    }
}

struct PricePoint: Identifiable {
    let id: Int
    let price: Double
}

struct OpenPosition {
    let direction: String
    let lots: Double
    let entry: Int
}

// Prices are whole "points": 110000 means 1.10000, and 10 points = 1 pip.
struct TradeView: View {
    @EnvironmentObject var store: Store
    @State private var price = 110000
    @State private var history: [PricePoint] = [PricePoint(id: 0, price: 1.1)]
    @State private var tick = 0
    @State private var position: OpenPosition?
    @State private var microLots = 1
    @State private var stopLoss = 20
    @State private var takeProfit = 40
    @State private var message = ""
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private func text(_ points: Int) -> String {
        String(format: "%.5f", Double(points) / 100000)
    }

    private func gain(_ p: OpenPosition) -> Int {
        p.direction == "BUY" ? price - p.entry : p.entry - price
    }

    private var range: ClosedRange<Double> {
        let values = history.map { $0.price }
        return ((values.min() ?? 1.1) - 0.0005)...((values.max() ?? 1.1) + 0.0005)
    }

    var body: some View {
        VStack(spacing: 0) {
            Header(subtitle: "Practice trading with virtual money")
            ScrollView {
                VStack(spacing: 12) {
                    Text("EUR/USD (simulated) \(text(price))").font(.headline)
                    Chart(history) { point in
                        LineMark(x: .value("Time", point.id), y: .value("Price", point.price))
                            .foregroundStyle(Color.green)
                    }
                    .chartYScale(domain: range)
                    .chartXAxis(.hidden)
                    .frame(height: 200)
                    .padding(8)
                    .background(Color.white)
                    .cornerRadius(10)
                    Text("Balance: $\(String(format: "%.2f", store.balance))").bold()
                    if let p = position {
                        Text("Open \(p.direction) at \(text(p.entry))  P/L: $\(String(format: "%.2f", Double(gain(p)) * p.lots))")
                    }
                    Stepper("Lots: \(String(format: "%.2f", Double(microLots) / 100))", value: $microLots, in: 1...100)
                    Stepper("Stop loss: \(stopLoss) pips", value: $stopLoss, in: 0...500, step: 5)
                    Stepper("Take profit: \(takeProfit) pips", value: $takeProfit, in: 0...500, step: 5)
                    HStack {
                        BigButton(title: "BUY", color: Theme.green) { open("BUY") }
                        BigButton(title: "SELL", color: Theme.red) { open("SELL") }
                        BigButton(title: "CLOSE", color: Theme.dark) { close("Trade closed") }
                    }
                    Text(message).font(.footnote)
                    ForEach(store.trades.prefix(30)) { t in
                        HStack {
                            Text("\(t.direction) \(String(format: "%.2f", t.lots))")
                            Spacer()
                            Text("$\(String(format: "%.2f", t.profit))")
                                .foregroundColor(t.profit < 0 ? Theme.red : Theme.green)
                        }
                        Divider()
                    }
                }
                .padding()
            }
            .background(Color(white: 0.95))
        }
        .onReceive(timer) { _ in move() }
    }

    private func move() {
        price += Int.random(in: -10...10) * 10
        tick += 1
        history.append(PricePoint(id: tick, price: Double(price) / 100000))
        if history.count > 60 { history.removeFirst() }
        if let p = position {
            if stopLoss > 0 && gain(p) <= -stopLoss * 10 {
                close("Stop loss hit")
            } else if takeProfit > 0 && gain(p) >= takeProfit * 10 {
                close("Take profit hit")
            }
        }
    }

    private func open(_ direction: String) {
        if position != nil {
            message = "Close the open trade first."
            return
        }
        // 2 pip spread
        let entry = direction == "BUY" ? price + 20 : price - 20
        position = OpenPosition(direction: direction, lots: Double(microLots) / 100, entry: entry)
        message = ""
    }

    private func close(_ reason: String) {
        guard let p = position else { return }
        let profit = Double(gain(p)) * p.lots
        store.add(Trade(direction: p.direction, lots: p.lots, entry: p.entry, exit: price, profit: profit, date: Date()))
        position = nil
        message = reason
    }
}
