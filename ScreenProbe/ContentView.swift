import SwiftUI

struct ContentView: View {
    @ObservedObject private var store = EventStore.shared
    @State private var listening = false

    private let listener = DarwinListener()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Image(systemName: listening ? "radio.fill" : "radio")
                            .foregroundStyle(listening ? .green : .gray)
                        Text(listening ? "监听中（含后台）" : "已停止")
                        Spacer()
                        Text("事件 \(store.events.count)")
                            .foregroundStyle(.secondary)
                    }
                    Button(listening ? "停止监听" : "开始监听") {
                        toggle()
                    }
                }

                Section {
                    Text("用法：点「开始监听」→ 锁屏 → 解锁 → 重复几次 → 回到此 App 看下面是否出现事件。若后台锁屏期间也能记录到事件，说明私有通知在此 iOS 版本可用。")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("注意：控制中心会显示「正在播放音频」（静音），这是后台保活所需。")
                        .font(.caption2).foregroundStyle(.orange)
                }

                Section("事件日志（最新在上）") {
                    if store.events.isEmpty {
                        Text("暂无事件 —— 试着锁屏/解锁几次").foregroundStyle(.secondary)
                    } else {
                        ForEach(store.events) { e in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(e.kind).font(.headline)
                                    Text(e.name).font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(Self.timeFmt.string(from: e.date))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Button("清空日志") { store.clear() }
                    }
                }
            }
            .navigationTitle("屏幕事件探针")
            .onAppear { startListening() }
        }
    }

    private func startListening() {
        listener.start()
        SilentAudioKeepAlive.shared.start()
        listening = true
    }

    private func toggle() {
        if listening {
            listener.stop()
            SilentAudioKeepAlive.shared.stop()
            listening = false
        } else {
            startListening()
        }
    }

    private static let timeFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .none
        f.timeStyle = .medium
        return f
    }()
}

#Preview { ContentView() }
