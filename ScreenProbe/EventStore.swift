import Foundation

struct ScreenEvent: Codable, Identifiable {
    let id: UUID
    let date: Date
    let name: String      // 原始通知名
    let kind: String      // 中文说明

    init(date: Date, name: String, kind: String) {
        self.id = UUID()
        self.date = date
        self.name = name
        self.kind = kind
    }
}

/// 事件日志，持久化到 Documents，方便锁屏多次后累计查看
final class EventStore: ObservableObject {
    static let shared = EventStore()

    @Published var events: [ScreenEvent] = []

    private let fm = FileManager.default
    private var fileURL: URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("events.json")
    }

    private init() { load() }

    func add(name: String, kind: String) {
        let e = ScreenEvent(date: Date(), name: name, kind: kind)
        DispatchQueue.main.async {
            self.events.insert(e, at: 0)
            self.save()
        }
    }

    func clear() {
        events.removeAll()
        save()
    }

    private func load() {
        guard let d = try? Data(contentsOf: fileURL),
              let arr = try? JSONDecoder().decode([ScreenEvent].self, from: d) else { return }
        self.events = arr
    }

    private func save() {
        guard let d = try? JSONEncoder().encode(events) else { return }
        try? d.write(to: fileURL, options: .atomic)
    }
}
