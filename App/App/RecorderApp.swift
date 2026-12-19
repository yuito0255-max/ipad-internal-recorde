import SwiftUI
import ReplayKit

@main
struct RecorderApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var files: [URL] = []
    private let appGroupID = "group.com.yuito0255.InternalRecorder"
    private let extensionID = "com.yuito0255.InternalRecorder.BroadcastExtension"

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("下のボタンを押して録音を開始")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                BroadcastPicker(extensionBundleID: extensionID)
                    .frame(width: 80, height: 80)

                List {
                    Section("録音済みファイル") {
                        if files.isEmpty {
                            Text("まだ録音データがありません")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(files, id: \.self) { url in
                                HStack {
                                    Text(url.lastPathComponent)
                                        .font(.footnote)
                                    Spacer()
                                    ShareLink(item: url) {
                                        Image(systemName: "square.and.arrow.up")
                                    }
                                }
                            }
                            .onDelete(perform: deleteFiles)
                        }
                    }
                }
            }
            .padding(.top)
            .navigationTitle("内部音声レコーダー")
            .toolbar {
                Button("更新") { loadFiles() }
            }
            .onAppear { loadFiles() }
        }
    }

    private func loadFiles() {
        guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID),
              let items = try? FileManager.default.contentsOfDirectory(at: container, includingPropertiesForKeys: nil) else {
            return
        }
        files = items.filter { $0.pathExtension == "m4a" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    private func deleteFiles(at offsets: IndexSet) {
        for index in offsets {
            try? FileManager.default.removeItem(at: files[index])
        }
        loadFiles()
    }
}

struct BroadcastPicker: UIViewRepresentable {
    let extensionBundleID: String

    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 80, height: 80))
        picker.preferredExtension = extensionBundleID
        picker.showsMicrophoneButton = false
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
