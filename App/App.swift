import SwiftUI
import UIKit
import WebKit
import Combine

@main
struct PaleLampApp: App {
    @StateObject private var manager = RespringManager()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(manager)
        }
    }
}

// MARK: - Manager (identique à avant, juste le nom)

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
            case info = "INFO", success = "OK", warning = "WARN", error = "ERROR"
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
        DispatchQueue.main.async { self.logs.append(LogEntry(level: level, message: message)) }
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
        timeoutWorkItem?.cancel(); timeoutWorkItem = nil
        webView?.removeFromSuperview(); webView = nil
        isRespirating = false
    }

    func incrementCount() {
        respringCount += 1
        UserDefaults.standard.set(respringCount, forKey: "respringCount")
    }
}

// MARK: - Payload (inchangé)

enum PayloadIntensity: String, CaseIterable, Identifiable {
    case soft, normal, hard, extreme
    var id: String { rawValue }
    var label: String {
        switch self {
        case .soft: return "Soft"; case .normal: return "Normal"
        case .hard: return "Hard"; case .extreme: return "Extreme"
        }
    }
    var divCount: Int {
        switch self {
        case .soft: return 200; case .normal: return 500
        case .hard: return 1000; case .extreme: return 2000
        }
    }
    var memoryMB: Int {
        switch self {
        case .soft: return 10; case .normal: return 20
        case .hard: return 50; case .extreme: return 100
        }
    }
    var html: String {
        """
        <!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1.0,maximum-scale=1.0,user-scalable=no"><style>body{margin:0;padding:0;background:#000;overflow:hidden}.container{perspective:1px;perspective-origin:9999999% 9999999%}.layer{position:absolute;width:100vw;height:100vh;backdrop-filter:blur(100px);-webkit-backdrop-filter:blur(100px);transform:translate3d(100000px,100000px,0px) rotateY(90deg);opacity:0.99}</style></head><body><div class="container" id="container"></div><script>const container=document.getElementById('container');for(let i=0;i<\(divCount);i++){let d=document.createElement('div');d.className='layer';d.style.transform='translate3d(100000px,100000px,'+i+'px) rotateY(90deg)';container.appendChild(d)}setInterval(function(){try{navigator.share({title:'R',text:'R'.repeat(100000)})}catch(e){}let x=new Uint8Array(1024*1024*\(memoryMB));crypto.getRandomValues(x)},0)</script></body></html>
        """
    }
}

// MARK: - Helper

func accentColorFromString(_ name: String) -> Color {
    switch name {
    case "Blue": return .blue; case "Purple": return .purple
    case "Red": return .red; case "Green": return .green
    case "Pink": return .pink; default: return .orange
    }
}

// MARK: - ContentView (UI type "toolbox")

struct ContentView: View {
    @EnvironmentObject var manager: RespringManager

    @AppStorage("accentColor") private var accentColor = "Orange"
    @AppStorage("payloadIntensity") private var payloadIntensity = PayloadIntensity.normal.rawValue
    @AppStorage("respringTimeout") private var respringTimeout: Double = 15
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("confirmBeforeRespring") private var confirmBeforeRespring = false

    // Faux réglages MobileGestalt (purement visuels, persistés mais sans effet système)
    @AppStorage("gestalt_dynamicIsland") private var gestaltDynamicIsland = false
    @AppStorage("gestalt_alwaysOn") private var gestaltAlwaysOn = false
    @AppStorage("gestalt_stageManager") private var gestaltStageManager = false
    @AppStorage("gestalt_chargeLimit") private var gestaltChargeLimit = false
    @AppStorage("gestalt_bootChime") private var gestaltBootChime = false
    @AppStorage("gestalt_regionCode") private var gestaltRegionCode = "US"
    @AppStorage("gestalt_deviceModel") private var gestaltDeviceModel = "iPhone16,2"

    @State private var showSettings = false
    @State private var showConfirm = false
    @State private var logoPulse = false

    private var tint: Color { accentColorFromString(accentColor) }
    private var intensity: PayloadIntensity { PayloadIntensity(rawValue: payloadIntensity) ?? .normal }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color.black, tint.opacity(0.12)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()

                List {
                    // Header
                    Section {
                        VStack(spacing: 10) {
                            Image(systemName: "wand.and.stars")
                                .font(.system(size: 50))
                                .foregroundStyle(tint)
                                .scaleEffect(logoPulse ? 1.08 : 1.0)
                                .shadow(color: tint.opacity(0.6), radius: logoPulse ? 16 : 6)
                                .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: logoPulse)
                            Text("PaleLamp").font(.largeTitle.weight(.bold)).foregroundStyle(.white)
                            Text("MobileGestalt Editor").font(.subheadline).foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .listRowBackground(Color.clear)
                    }

                    // Stats
                    Section {
                        HStack(spacing: 12) {
                            MiniStat(title: "Resprings", value: "\(manager.respringCount)", tint: tint)
                            MiniStat(title: "Intensity", value: intensity.label, tint: tint)
                            MiniStat(title: "Timeout", value: "\(Int(respringTimeout))s", tint: tint)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }

                    // MobileGestalt Tweaks (faux réglages visuels)
                    Section("MobileGestalt Tweaks") {
                        Toggle("Dynamic Island", isOn: $gestaltDynamicIsland)
                        Toggle("Always-On Display", isOn: $gestaltAlwaysOn)
                        Toggle("Stage Manager", isOn: $gestaltStageManager)
                        Toggle("Charge Limit (80%)", isOn: $gestaltChargeLimit)
                        Toggle("Boot Chime", isOn: $gestaltBootChime)
                        Picker("Region Code", selection: $gestaltRegionCode) {
                            Text("US").tag("US"); Text("CN").tag("CN")
                            Text("HK").tag("HK"); Text("JP").tag("JP")
                            Text("GB").tag("GB")
                        }
                        Picker("Device Model", selection: $gestaltDeviceModel) {
                            Text("iPhone16,2").tag("iPhone16,2")
                            Text("iPhone17,1").tag("iPhone17,1")
                            Text("iPad16,3").tag("iPad16,3")
                        }
                    }
                    .tint(tint)

                    // Respring
                    Section("Respring") {
                        Button {
                            if hapticsEnabled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
                            if confirmBeforeRespring { showConfirm = true } else { startRespring() }
                        } label: {
                            HStack {
                                Image(systemName: manager.isRespirating ? "hourglass" : "arrow.clockwise")
                                Text(manager.isRespirating ? "Respirating..." : "Respring Now")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(tint))
                            .foregroundStyle(.white)
                        }
                        .disabled(manager.isRespirating)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }

                    // Console
                    Section("Console") {
                        if manager.logs.isEmpty {
                            Text("No logs yet.").font(.system(size: 12, design: .monospaced)).foregroundStyle(.gray)
                        } else {
                            ForEach(manager.logs.suffix(15)) { entry in
                                HStack(alignment: .top, spacing: 4) {
                                    Text(entry.date, style: .time).foregroundStyle(.gray)
                                    Text("[\(entry.level.rawValue)]").foregroundStyle(entry.level.color).fontWeight(.bold)
                                    Text(entry.message).foregroundStyle(.white)
                                }
                                .font(.system(size: 11, design: .monospaced))
                            }
                        }
                        Button("Clear Console") { manager.clearLogs() }.tint(tint)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape.fill").foregroundStyle(tint) }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .alert("Respring now?", isPresented: $showConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Respring", role: .destructive) { startRespring() }
            } message: { Text("The screen will turn black and SpringBoard will restart.") }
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

// MARK: - Mini Stat

struct MiniStat: View {
    let title: String; let value: String; let tint: Color
    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.weight(.bold)).foregroundStyle(tint)
            Text(title).font(.caption2).foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.05)))
    }
}

// MARK: - SettingsView

struct SettingsView: View {
    @AppStorage("accentColor") private var accentColor = "Orange"
    @AppStorage("payloadIntensity") private var payloadIntensity = PayloadIntensity.normal.rawValue
    @AppStorage("respringTimeout") private var respringTimeout: Double = 15
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("confirmBeforeRespring") private var confirmBeforeRespring = false

    @Environment(\.dismiss) private var dismiss
    private var tint: Color { accentColorFromString(accentColor) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Accent Color", selection: $accentColor) {
                        ForEach(["Orange", "Blue", "Purple", "Red", "Green", "Pink"], id: \.self) { Text($0) }
                    }.pickerStyle(.menu)
                }
                Section("Respring") {
                    Picker("Payload Intensity", selection: $payloadIntensity) {
                        ForEach(PayloadIntensity.allCases) { Text($0.label).tag($0.rawValue) }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Timeout: \(Int(respringTimeout))s").font(.subheadline.weight(.medium))
                        Slider(value: $respringTimeout, in: 5...30, step: 1)
                    }
                    Toggle("Confirmation avant respring", isOn: $confirmBeforeRespring)
                }
                Section("Feedback") {
                    Toggle("Haptique au tap", isOn: $hapticsEnabled)
                }
                Section("About") {
                    LabeledContent("Version", value: "0.2.1")
                    LabeledContent("Application", value: "PaleLamp")
                    LabeledContent("Engine", value: "PaleLamp Sandbox")
                }
            }
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.tint(tint) }
            }
        }
        .preferredColorScheme(.dark).presentationDetents([.medium, .large]).tint(tint)
    }
}
