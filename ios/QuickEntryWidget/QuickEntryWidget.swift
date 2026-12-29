import AppIntents
import SwiftUI
import WidgetKit

/// Uygulamayla paylaşılan alan. Kayıtlar `w_pending` kuyruğuna yazılır, uygulama
/// açıldığında veritabanına aktarılır (bkz. lib/controller/widget_bridge.dart).
enum Store {
  static let defaults = UserDefaults(suiteName: "group.com.example.dekazaApp")

  static var pending: [[String: Any]] {
    get {
      guard let raw = defaults?.string(forKey: "w_pending"), let data = raw.data(using: .utf8),
        let list = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
      else { return [] }
      return list
    }
    set {
      guard let data = try? JSONSerialization.data(withJSONObject: newValue) else { return }
      defaults?.set(String(data: data, encoding: .utf8), forKey: "w_pending")
    }
  }

  static var amounts: [Int] {
    let list = (defaults?.string(forKey: "w_presets") ?? "").split(separator: ",").compactMap { Int($0) }
    return list.count == 4 ? list : [50, 100, 250, 500]
  }

  static var selected: Int {
    get { min(max(defaults?.object(forKey: "w_selected") as? Int ?? 1, 0), 3) }
    set { defaults?.set(newValue, forKey: "w_selected") }
  }

  static func kurus(_ key: String) -> Int { Int(defaults?.string(forKey: key) ?? "") ?? 0 }
}

struct SelectAmount: AppIntent {
  static var title: LocalizedStringResource = "Tutar seç"
  static var isDiscoverable = false
  @Parameter(title: "Sıra") var index: Int

  init() {}
  init(_ index: Int) { self.index = index }

  func perform() async throws -> some IntentResult {
    Store.selected = index
    return .result()
  }
}

struct AddEntry: AppIntent {
  static var title: LocalizedStringResource = "Gelir ya da gider ekle"
  static var isDiscoverable = false
  @Parameter(title: "Gelir") var income: Bool

  init() {}
  init(income: Bool) { self.income = income }

  func perform() async throws -> some IntentResult {
    Store.pending.append([
      "id": UUID().uuidString,
      "k": Store.amounts[Store.selected] * 100,
      "in": income,
      "t": Int(Date().timeIntervalSince1970 * 1000),
    ])
    return .result()
  }
}

struct UndoEntry: AppIntent {
  static var title: LocalizedStringResource = "Son kaydı geri al"
  static var isDiscoverable = false

  func perform() async throws -> some IntentResult {
    if !Store.pending.isEmpty { Store.pending.removeLast() }
    return .result()
  }
}

struct Snapshot: TimelineEntry {
  let date: Date
  var label = "Bütçenden kalan"
  var value = "4.250 ₺"
  var amounts = [50, 100, 250, 500]
  var selected = 1
  var canUndo = false

  static func current() -> Snapshot {
    let now = Date()
    var balance = Store.kurus("w_balance")
    var spent = Store.defaults?.string(forKey: "w_month") == month(now) ? Store.kurus("w_spent") : 0
    let queue = Store.pending
    for item in queue {
      let amount = item["k"] as? Int ?? 0
      if item["in"] as? Bool == true {
        balance += amount
      } else {
        balance -= amount
        let at = Date(timeIntervalSince1970: Double(item["t"] as? Int ?? 0) / 1000)
        if month(at) == month(now) { spent += amount }
      }
    }
    let budget = Store.kurus("w_budget")
    var label = "Toplam bakiye"
    var value = balance
    if budget > 0 {
      label = spent <= budget ? "Bütçenden kalan" : "Bütçeni aştın"
      value = abs(budget - spent)
    }
    // Dokunuşun işlendiği, etiketteki son kayıttan anlaşılır.
    if let last = queue.last {
      label = (last["in"] as? Bool == true ? "+" : "−") + money(last["k"] as? Int ?? 0) + " eklendi"
    }
    return Snapshot(
      date: now, label: label, value: money(value), amounts: Store.amounts, selected: Store.selected,
      canUndo: !queue.isEmpty)
  }

  private static func month(_ date: Date) -> String {
    let c = Calendar(identifier: .gregorian).dateComponents([.year, .month], from: date)
    return "\(c.year ?? 0)-\(c.month ?? 0)"
  }

  static func number(_ value: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.locale = Locale(identifier: "tr_TR")
    return f.string(from: NSNumber(value: value)) ?? "\(value)"
  }

  static func money(_ kurus: Int) -> String {
    let lira = Int((Double(abs(kurus)) / 100).rounded())
    return (kurus < 0 && lira > 0 ? "−" : "") + number(lira) + " ₺"
  }
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> Snapshot { Snapshot(date: Date()) }

  func getSnapshot(in context: Context, completion: @escaping (Snapshot) -> Void) {
    completion(context.isPreview ? Snapshot(date: Date()) : .current())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Snapshot>) -> Void) {
    // Ay değişince harcama sıfırlansın diye gece yarısı yenilenir.
    let calendar = Calendar.current
    let midnight = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date())
    completion(Timeline(entries: [.current()], policy: .after(midnight)))
  }
}

private let cherry = Color(red: 0.290, green: 0.063, blue: 0.133)
private let red = Color(red: 0.902, green: 0.224, blue: 0.275)
private let teal = Color(red: 0, green: 0.498, blue: 0.459)
private let soft = Color(red: 0.867, green: 0.714, blue: 0.753)

struct QuickEntryView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Snapshot

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .top, spacing: 6) {
        VStack(alignment: .leading, spacing: 1) {
          Text(entry.label).font(.caption).foregroundStyle(soft)
          Text(entry.value).font(.title2.bold()).foregroundStyle(.white)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        Spacer(minLength: 0)
        if entry.canUndo {
          Button(intent: UndoEntry()) {
            Image(systemName: "arrow.uturn.backward").frame(width: 32, height: 32)
          }
          .accessibilityLabel("Son kaydı geri al")
        }
        if family != .systemSmall {
          Link(destination: URL(string: "dekaza://add?homeWidget")!) {
            Image(systemName: "square.and.pencil").frame(width: 32, height: 32)
          }
          .accessibilityLabel("Ayrıntılı ekle")
        }
      }
      .foregroundStyle(.white)

      if family == .systemSmall {
        // Küçük boyda tek düğme sıradaki tutara geçer.
        chip(entry.selected, next: (entry.selected + 1) % 4, on: true)
      } else {
        HStack(spacing: 6) {
          ForEach(0..<4, id: \.self) { i in chip(i, next: i, on: i == entry.selected) }
        }
      }

      HStack(spacing: 6) {
        action("− Gider", short: "minus", income: false, color: red)
        action("+ Gelir", short: "plus", income: true, color: teal)
      }
    }
    .buttonStyle(.plain)
    .widgetURL(URL(string: "dekaza://home?homeWidget"))
    .containerBackground(cherry, for: .widget)
  }

  private func chip(_ index: Int, next: Int, on: Bool) -> some View {
    Button(intent: SelectAmount(next)) {
      Text(Snapshot.number(entry.amounts[index]) + (family == .systemSmall ? " ₺" : ""))
        .font(.subheadline.weight(.semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(on ? cherry : .white)
        .background(on ? Color.white : Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
    }
  }

  private func action(_ title: String, short: String, income: Bool, color: Color) -> some View {
    Button(intent: AddEntry(income: income)) {
      Group {
        if family == .systemSmall { Image(systemName: short) } else { Text(title) }
      }
      .font(.headline)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .foregroundStyle(.white)
      .background(color, in: RoundedRectangle(cornerRadius: 12))
    }
    .accessibilityLabel(income ? "Gelir ekle" : "Gider ekle")
  }
}

@main
struct QuickEntryWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "QuickEntryWidget", provider: Provider()) { QuickEntryView(entry: $0) }
      .configurationDisplayName("Hızlı gelir gider")
      .description("Uygulamayı açmadan gelir ve gider ekle.")
      .supportedFamilies([.systemSmall, .systemMedium])
  }
}
