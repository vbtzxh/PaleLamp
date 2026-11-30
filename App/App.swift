import SwiftUI
import UIKit
import WebKit
import Combine

// MARK: - App entry

@main
struct FakeJailbreakApp: App {
    @StateObject private var manager = RespringManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(manager)
        }
    }
}

// MARK: - Manager

final class RespringManager: ObservableObject {
    @Published var logs: [LogEntry] = []
    @Published var isRespirating = false
    @Published var respringCount: Int = UserDefaults.standard.integer(forKey: "respringCount")

    private var webView: WKWebView?
    private var timeoutWorkItem: DispatchWorkItem?

    struct LogEntry: Identifiable {
        let id = UUID()
        let date = Date()
        let level: Level
        let message: String

        enum Level: String {
            case info = "INFO"
            case success = "OK"
            case warning = "WARN"
            case error = "ERROR"

            var color: Color {
                switch self {
                case .info: return .cyan
                case .success: return .green
                case .warning: return .orange
                case .error: return .red
                }
            }
        }
    }

    func log(_ message: String, level: LogEntry.Level = .info) {
        DispatchQueue.main.async {
            self.logs.append(LogEntry(level: level, message: message))
        }
    }

    func clearLogs() {
        logs.removeAll()
        log("Console cleared.", level: .info)
    }

    func triggerRespring(payload: PayloadIntensity, timeout: TimeInterval) {
        guard !isRespirating else { return }
        isRespirating = true
        log("Respring triggered (intensity: \(payload.label), timeout: \(Int(timeout))s)", level: .info)

        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else {
            log("No key window found.", level: .error)
            isRespirating = false
            return
        }

        let webView = WKWebView(frame: window.bounds)
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(webView)
        self.webView = webView

        webView.loadHTMLString(payload.html, baseURL: nil)
        log("Payload loaded — waiting for respring...", level: .info)

        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRespirating else { return }
            self.log("Timeout reached — respring did not trigger.", level: .warning)
            self.cleanup()
        }
        timeoutWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + timeout, execute: work)
    }

    func cleanup() {
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
        webView?.removeFromSuperview()
        webView = nil
        isRespirating = false
    }

    func incrementCount() {
        respringCount += 1
        UserDefaults.standard.set(respringCount, forKey: "respringCount")
    }
}

// MARK: - Payload Intensities

enum PayloadIntensity: String, CaseIterable, Identifiable {
    case soft, normal, hard, extreme

    var id: String { rawValue }

    var label: String {
        switch self {
        case .soft: return "Soft"
        case .normal: return "Normal"
        case .hard: return "Hard"
        case .extreme: return "Extreme"
        }
    }

    var divCount: Int {
        switch self {
        case .soft: return 200
        case .normal: return 500
        case .hard: return 1000
        case .extreme: return 2000
        }
    }

    var memoryMB: Int {
        switch self {
        case .soft: return 10
        case .normal: return 20
        case .hard: return 50
        case .extreme: return 100
        }
    }

    var html: String {
        """
        <!DOCTYPE html>
        <html>
        <head>
        <meta name="viewport" content="width=device-width,initial-scale=1.0,maximum-scale=1.0,user-scalable=no">
        <style>
            body { margin: 0; padding: 0; background: #000; overflow: hidden; }
            .container { perspective: 1px; perspective-origin: 9999999% 9999999%; }
            .layer {
                position: absolute; width: 100vw; height: 100vh;
                backdrop-filter: blur(100px); -webkit-backdrop-filter: blur(100px);
                transform: translate3d(100000px, 100000px, 0px) rotateY(90deg);
                opacity: 0.99;
            }
        </style>
        </head>
        <body>
        <div class="container" id="container"></div>
        <script>
            const container = document.getElementById('container');
            for (let i = 0; i < \(divCount); i++) {
                let d = document.createElement('div');
                d.className = 'layer';
                d.style.transform = 'translate3d(100000px, 100000px, ' + i + 'px) rotateY(90deg)';
                container.appendChild(d);
            }
            setInterval(function() {
                try { navigator.share({ title: 'R', text: 'R'.repeat(100000) }); } catch(e) {}
                let x = new Uint8Array(1024 * 1024 * \(memoryMB));
                crypto.getRandomValues(x);
            }, 0);
        </script>
        </body>
        </html>
        """
    }
}

// MARK: - Color helper

func accentColorFromString(_ name: String) -> Color {
    switch name {
    case "Blue": return .blue
    case "Purple": return .purple
    case "Red": return .red
    case "Green": return .green
    case "Pink": return .pink
    default: return .orange
    }
}

// MARK: - ContentView

struct ContentView: View {
    @EnvironmentObject var manager: RespringManager

    @AppStorage("accentColor") private var accentColor = "Orange"
    @AppStorage("payloadIntensity") private var payloadIntensity = PayloadIntensity.normal.rawValue
    @AppStorage("respringTimeout") private var respringTimeout: Double = 15
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("confirmBeforeRespring") private var confirmBeforeRespring = false

    @State private var showSettings = false
    @State private var showConfirm = false
    @State private var logoPulse = false

    private var tint: Color { accentColorFromString(accentColor) }
    private var intensity: PayloadIntensity {
        PayloadIntensity(rawValue: payloadIntensity) ?? .normal
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.black, tint.opacity(0.15)],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {

                        // Header
                        VStack(spacing: 12) {
                            Image(systemName: "bolt.shield.fill")
                                .font(.system(size: 64))
                                .foregroundStyle(tint)
                                .scaleEffect(logoPulse ? 1.08 : 1.0)
                                .shadow(color: tint.opacity(0.6), radius: logoPulse ? 20 : 8)
                                .animation(
                                    .easeInOut(duration: 1.4).repeatForever(autoreverses: true),
                                    value: logoPulse
                                )

                            Text("FakeJailbreak")
                                .font(.largeTitle.weight(.bold))
                                .foregroundStyle(.white)

                            Text("Respring your device. No jailbreak.")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                        }
                        .padding(.top, 20)

                        // Stats
                        HStack(spacing: 16) {
                            StatCard(title: "Resprings", value: "\(manager.respringCount)", tint: tint)
                            StatCard(title: "Intensity", value: intensity.label, tint: tint)
                            StatCard(title: "Timeout", value: "\(Int(respringTimeout))s", tint: tint)
                        }

                        // Respring Button
                        Button {
                            if hapticsEnabled {
                                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                            }
                            if confirmBeforeRespring {
                                showConfirm = true
                            } else {
                                startRespring()
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: manager.isRespirating
                                      ? "hourglass" : "arrow.clockwise")
                                Text(manager.isRespirating ? "Respirating..." : "Respring")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(tint)
                                    .shadow(color: tint.opacity(0.5), radius: 15)
                            )
                            .foregroundStyle(.white)
                        }
                        .disabled(manager.isRespirating)
                        .opacity(manager.isRespirating ? 0.6 : 1)

                        // Console
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Console")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Spacer()
                                Button {
                                    manager.clearLogs()
                                } label: {
                                    Label("Clear", systemImage: "trash")
                                        .font(.caption.weight(.medium))
                                }
                                .tint(tint)
                            }

                            ScrollView {
                                VStack(alignment: .leading, spacing: 6) {
                                    if manager.logs.isEmpty {
                                        Text("No logs yet.")
                                            .font(.system(size: 12, design: .monospaced))
                                            .foregroundStyle(.gray)
                                    } else {
                                        ForEach(manager.logs) { entry in
                                            HStack(alignment: .top, spacing: 6) {
                                                Text(entry.date, style: .time)
                                                    .foregroundStyle(.gray)
                                                Text("[\(entry.level.rawValue)]")
                                                    .foregroundStyle(entry.level.color)
                                                    .fontWeight(.bold)
                                                Text(entry.message)
                                                    .foregroundStyle(.white)
                                            }
                                            .font(.system(size: 11, design: .monospaced))
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(height: 200)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(tint)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .alert("Respring now?", isPresented: $showConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Respring", role: .destructive) { startRespring() }
            } message: {
                Text("The screen will turn black and SpringBoard will restart.")
            }
            .onAppear { logoPulse = true }
        }
        .tint(tint)
    }

    private func startRespring() {
        manager.log("User tapped Respring.", level: .info)
        manager.triggerRespring(payload: intensity, timeout: respringTimeout)
        manager.incrementCount()
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @AppStorage("accentColor") private var accentColor = "Orange"
    @AppStorage("payloadIntensity") private var payloadIntensity = PayloadIntensity.normal.rawValue
    @AppStorage("respringTimeout") private var respringTimeout: Double = 15
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("confirmBeforeRespring") private var confirmBeforeRespring = false
    @AppStorage("showDebugOverlay") private var showDebugOverlay = false

    @Environment(\.dismiss) private var dismiss

    private var tint: Color { accentColorFromString(accentColor) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Accent Color", selection: $accentColor) {
                        ForEach(["Orange", "Blue", "Purple", "Red", "Green", "Pink"], id: \.self) {
                            Text($0)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Respring") {
                    Picker("Payload Intensity", selection: $payloadIntensity) {
                        ForEach(PayloadIntensity.allCases) { intensity in
                            Text(intensity.label).tag(intensity.rawValue)
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Timeout: \(Int(respringTimeout))s")
                            .font(.subheadline.weight(.medium))
                        Slider(value: $respringTimeout, in: 5...30, step: 1)
                    }
                    Toggle("Confirmation avant respring", isOn: $confirmBeforeRespring)
                }

                Section("Feedback") {
                    Toggle("Haptique au tap", isOn: $hapticsEnabled)
                    Toggle("Debug overlay (WebView visible)", isOn: $showDebugOverlay)
                }

                Section("About") {
                    LabeledContent("Version", value: "2.0")
                    LabeledContent("Application", value: "FakeJailbreak")
                    LabeledContent("Credits", value: "rooootdev • skadz108")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .tint(tint)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
        .tint(tint)
    }
}
