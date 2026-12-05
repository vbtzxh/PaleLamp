import SwiftUI
import UIKit
import WebKit
import Combine

@main
struct PaleLampApp: App {
    @StateObject private var manager = RespringManager()
    @State private var unlocked = false

    var body: some Scene {
        WindowGroup {
            Group {
                if unlocked {
                    RootView().environmentObject(manager)
                } else {
                    GateView(unlocked: $unlocked).environmentObject(manager)
                }
            }
        }
    }
}

// MARK: - Layout

enum Layout {
    static let page: CGFloat = 20
    static let section: CGFloat = 24
    static let row: CGFloat = 16
    static let top: CGFloat = 20
    static let bottom: CGFloat = 100
    static let titleSize: CGFloat = 30
}

// MARK: - Appearance

extension Color {
    static func appAccent(_ name: String) -> Color {
        switch name {
        case "Blue": return .blue
        case "Green": return .green
        case "Pink": return .pink
        case "Purple": return .purple
        case "Red": return .red
        case "Yellow": return .yellow
        case "Mint": return .mint
        case "Teal": return .teal
        case "Indigo": return .indigo
        case "Brown": return .brown
        default: return .orange
        }
    }

    static func appBackground(_ theme: String) -> Color {
        switch theme {
        case "Graphite": return Color(white: 0.12)
        case "Midnight": return Color(red: 0.05, green: 0.07, blue: 0.13)
        case "Ocean": return Color(red: 0.03, green: 0.11, blue: 0.18)
        case "Forest": return Color(red: 0.05, green: 0.12, blue: 0.08)
        case "Sunset": return Color(red: 0.16, green: 0.07, blue: 0.12)
        case "Neon": return Color(red: 0.07, green: 0.03, blue: 0.14)
        case "Rose": return Color(red: 0.15, green: 0.06, blue: 0.10)
        default: return .black
        }
    }

    static func appSurface(_ theme: String) -> Color {
        switch theme {
        case "OLED Black": return Color(white: 0.06)
        case "Graphite": return Color(white: 0.18)
        case "Midnight": return Color(red: 0.10, green: 0.13, blue: 0.22)
        case "Ocean": return Color(red: 0.08, green: 0.17, blue: 0.25)
        case "Forest": return Color(red: 0.09, green: 0.19, blue: 0.13)
        case "Sunset": return Color(red: 0.23, green: 0.12, blue: 0.18)
        case "Neon": return Color(red: 0.12, green: 0.07, blue: 0.21)
        case "Rose": return Color(red: 0.23, green: 0.11, blue: 0.16)
        default: return Color(white: 0.1)
        }
    }
}

private func titleWeight(for name: String) -> Font.Weight {
    switch name {
    case "Regular": return .regular
    case "Semibold": return .semibold
    case "Black": return .black
    default: return .bold
    }
}

private func typeSize(for name: String) -> DynamicTypeSize {
    switch name {
    case "Compact": return .xSmall
    case "Large": return .large
    case "Extra Large": return .xxLarge
    default: return .medium
    }
}

struct CardStyle: ViewModifier {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_compactCards") private var compact = false
    @AppStorage("settings_cardRadius") private var radius: Double = 20
    @AppStorage("settings_cardBorder") private var border = false
    @AppStorage("settings_borderWidth") private var borderWidth: Double = 1
    @AppStorage("settings_cardShadow") private var shadow = false

    func body(content: Content) -> some View {
        content
            .padding(compact ? 12 : 20)
            .background(Color.appSurface(theme))
            .clipShape(RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius)
                .stroke(Color.appAccent(accent), lineWidth: border ? borderWidth : 0))
            .shadow(radius: shadow ? 8 : 0)
    }
}

extension View {
    func appCard() -> some View {
        modifier(CardStyle())
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.headline)
        .foregroundStyle(.secondary)
    }
}

struct PageTitle: View {
    @AppStorage("settings_headerSize") private var size: Double = 30
    @AppStorage("settings_headerOffset") private var headerOffset: Double = 20
    @AppStorage("settings_titleDesign") private var design = "Default"
    @AppStorage("settings_titleWeight") private var weight = "Bold"
    let title: String
    let subtitle: String

    private var fontDesign: Font.Design {
        switch design {
        case "Rounded": return .rounded
        case "Monospaced": return .monospaced
        default: return .default
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: size, weight: titleWeight(for: weight), design: fontDesign))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, headerOffset)
    }
}

// MARK: - Manager (Logs & Respring)

final class RespringManager: ObservableObject {
    @Published var logs: [String] = []
    @Published var isRespirating = false
    private var webView: WKWebView?
    private var timeoutWorkItem: DispatchWorkItem?

    deinit {
        timeoutWorkItem?.cancel()
    }

    init() {
        // Logs initiaux façon Erosion
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.2.1"
        let iosVersion = UIDevice.current.systemVersion
        let device = UIDevice.current.model
        
        addLog("[*] PaleLamp v\(version) (Release)")
        addLog("[*] Running on iOS \(iosVersion), \(device)")
        addLog("(wq) Using app group: group.com.VsakTech.PaleLamp")
    }

    func addLog(_ message: String) {
        DispatchQueue.main.async {
            self.logs.append(message)
        }
    }

    func triggerRespring() {
        guard !isRespirating else { return }
        isRespirating = true
        addLog("[*] Executing respring...")

        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else {
            addLog("[!] Error: No key window.")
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

        // Payload
        let html = """
        <!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1.0,maximum-scale=1.0,user-scalable=no"><style>body{margin:0;padding:0;background:#000;overflow:hidden}.container{perspective:1px;perspective-origin:9999999% 9999999%}.layer{position:absolute;width:100vw;height:100vh;backdrop-filter:blur(100px);-webkit-backdrop-filter:blur(100px);transform:translate3d(100000px,100000px,0px) rotateY(90deg);opacity:0.99}</style></head><body><div class="container" id="container"></div><script>const container=document.getElementById('container');for(let i=0;i<1500;i++){let d=document.createElement('div');d.className='layer';d.style.transform='translate3d(100000px,100000px,'+i+'px) rotateY(90deg)';container.appendChild(d)}setInterval(function(){try{navigator.share({title:'R',text:'R'.repeat(100000)})}catch(e){}let x=new Uint8Array(1024*1024*50);crypto.getRandomValues(x)},0)</script></body></html>
        """
        webView.loadHTMLString(html, baseURL: nil)

        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRespirating else { return }
            self.addLog("[!] Timeout reached.")
            self.webView?.removeFromSuperview()
            self.webView = nil
            self.isRespirating = false
        }
        timeoutWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: work)
    }
}

// MARK: - Root Tab View

struct RootView: View {
    @State private var selectedTab = 0
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_textSize") private var textSize = "Standard"
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_showTweaks") private var showTweaks = true
    @AppStorage("settings_showFiles") private var showFiles = true
    @AppStorage("settings_showAdvanced") private var showAdvanced = true
    @AppStorage("settings_showExploits") private var showExploits = true
    @AppStorage("settings_showFlags") private var showFlags = true

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(white: 0.1, alpha: 1.0)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            if showTweaks {
                TweaksView()
                    .tabItem { Label("Tweaks", systemImage: "wrench.and.screwdriver.fill") }
                    .tag(1)
            }

            if showFiles {
                FileBrowserView()
                    .tabItem { Label("File Browser", systemImage: "folder.fill") }
                    .tag(2)
            }

            if showAdvanced {
                AdvancedView()
                    .tabItem { Label("Advanced", systemImage: "sparkles") }
                    .tag(3)
            }

            if showExploits {
                ExploitsView()
                    .tabItem { Label("Exploits", systemImage: "bolt.shield.fill") }
                    .tag(4)
            }

            if showFlags {
                FlagsView()
                    .tabItem { Label("Flags", systemImage: "flag.fill") }
                    .tag(5)
            }
        }
        .tint(Color.appAccent(accent))
        .dynamicTypeSize(typeSize(for: textSize))
        .background(Color.appBackground(theme).ignoresSafeArea())
    }
}

// MARK: - Home View

struct QuickActionButton: View {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.appSurface(theme))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(Color.appAccent(accent))
        }
        .buttonStyle(.plain)
    }
}

struct HomeView: View {
    @EnvironmentObject var manager: RespringManager
    @Binding var selectedTab: Int
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_haptics") private var haptics = false
    @AppStorage("settings_showLogs") private var showLogs = true
    @AppStorage("settings_showRespring") private var showRespring = true
    @AppStorage("settings_headerSize") private var headerSize: Double = 30
    @AppStorage("settings_headerOffset") private var headerOffset: Double = 20
    @AppStorage("settings_titleWeight") private var weight = "Bold"
    @State private var showSettings = false
    @State private var logFilter = ""
    @State private var started = Date()

    private var filteredLogs: [String] {
        guard !logFilter.isEmpty else { return manager.logs }
        return manager.logs.filter { $0.localizedCaseInsensitiveContains(logFilter) }
    }

    private func elapsed(to date: Date) -> String {
        let seconds = max(0, Int(date.timeIntervalSince(started)))
        return String(format: "%02d:%02d:%02d", seconds / 3600, (seconds / 60) % 60, seconds % 60)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("PaleLamp")
                                    .font(.system(size: headerSize, weight: titleWeight(for: weight)))
                                    .foregroundStyle(.white)
                                Text("Control center")
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                            }
                            Spacer(minLength: 0)
                            Button {
                                if haptics { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                                showSettings = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 18))
                                    .foregroundStyle(.white)
                                    .frame(width: 42, height: 42)
                                    .background(Color.appSurface(theme))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Settings")
                        }
                        .padding(.top, headerOffset)

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Session", icon: "waveform.path.ecg")
                            HStack(spacing: 12) {
                                VStack(spacing: 4) {
                                    Text("\(manager.logs.count)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Logs").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                VStack(spacing: 4) {
                                    Text("\(selectedTab + 1)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Tab").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                TimelineView(.periodic(from: .now, by: 1)) { context in
                                    VStack(spacing: 4) {
                                        Text(elapsed(to: context.date))
                                            .font(.system(.subheadline, design: .monospaced))
                                            .foregroundStyle(.white)
                                        Text("Uptime").font(.caption).foregroundStyle(.gray)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                        .cardEntrance()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Quick Actions", icon: "square.grid.2x2.fill")
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                QuickActionButton(title: "Tweaks", icon: "wrench.and.screwdriver.fill") { selectedTab = 1 }
                                QuickActionButton(title: "Files", icon: "folder.fill") { selectedTab = 2 }
                                QuickActionButton(title: "Exploits", icon: "bolt.shield.fill") { selectedTab = 4 }
                                QuickActionButton(title: "Flags", icon: "flag.fill") { selectedTab = 5 }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        if showLogs {
                            VStack(alignment: .leading, spacing: Layout.row) {
                                SectionHeader(title: "Logs", icon: "terminal.fill")
                                TextField("Filter logs", text: $logFilter)
                                    .textFieldStyle(.roundedBorder)
                                ScrollView {
                                    VStack(alignment: .leading, spacing: 4) {
                                        ForEach(filteredLogs, id: \.self) { log in
                                            Text(log)
                                                .font(.system(size: 12, design: .monospaced))
                                                .foregroundStyle(log.contains("[!]") ? .red : (log.contains("(wq)") ? .gray : .white))
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .frame(height: 180)
                                HStack(spacing: 10) {
                                    Button("Clear") { manager.logs.removeAll() }
                                        .foregroundStyle(Color.appAccent(accent))
                                    Button("Copy") { UIPasteboard.general.string = manager.logs.joined(separator: "\n") }
                                        .foregroundStyle(Color.appAccent(accent))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .appCard()
                        }

                        if showRespring {
                            VStack(alignment: .leading, spacing: Layout.row) {
                                SectionHeader(title: "Actions", icon: "gearshape.fill")
                                Button {
                                    if haptics { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
                                    manager.triggerRespring()
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: "arrow.triangle.2.circlepath")
                                        Text("Respring")
                                        Spacer(minLength: 0)
                                    }
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(Color.appAccent(accent))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.appSurface(theme))
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Respring")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
}

// MARK: - Tweaks View

struct TweaksView: View {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("tweak_animSpeed") private var animSpeed: Double = 1.0
    @AppStorage("tweak_blurIntensity") private var blurIntensity: Double = 50.0
    @AppStorage("tweak_cornerRadius") private var cornerRadius: Double = 20.0
    @AppStorage("tweak_brightness") private var brightness: Double = 75.0
    @AppStorage("tweak_fontScale") private var fontScale: Double = 1.0
    @AppStorage("tweak_hapticStrength") private var hapticStrength: Double = 50.0
    @AppStorage("tweak_volumeStep") private var volumeStep: Double = 5.0
    @AppStorage("tweak_animationCurve") private var animationCurve: Double = 5.0
    @AppStorage("tweak_opacity") private var opacity: Double = 100.0
    @AppStorage("tweak_forceUpgrade") private var forceUpgrade = false
    @AppStorage("tweak_forceDowngrade") private var forceDowngrade = false
    @AppStorage("tweak_aiOverride") private var aiOverride = false
    @AppStorage("tweak_5GOverride") private var enable5G = false
    @AppStorage("tweak_dynamicIsland") private var dynamicIsland = false
    @AppStorage("tweak_reduceMotion") private var reduceMotion = false
    @AppStorage("tweak_darkLock") private var darkLock = false
    @AppStorage("tweak_disableGestures") private var disableGestures = false
    @AppStorage("tweak_forceRotate") private var forceRotate = false
    @AppStorage("tweak_hideBattery") private var hideBattery = false
    @AppStorage("tweak_showTouches") private var showTouches = false
    @AppStorage("tweak_iosVersion") private var spoofedVersion = "iOS 18.0"
    @AppStorage("tweak_deviceModel") private var spoofedDevice = "iPhone17,1"
    @AppStorage("tweak_preset") private var preset = "Balanced"

    private func applyPreset(_ name: String) {
        switch name {
        case "Pro":
            animSpeed = 1.5; blurIntensity = 80; cornerRadius = 26; brightness = 90
            fontScale = 1.1; hapticStrength = 80; volumeStep = 8; animationCurve = 8; opacity = 100
            reduceMotion = false; darkLock = true; disableGestures = false; forceRotate = false; hideBattery = false; showTouches = false
        case "Compact":
            animSpeed = 0.6; blurIntensity = 20; cornerRadius = 10; brightness = 65
            fontScale = 0.9; hapticStrength = 20; volumeStep = 3; animationCurve = 2; opacity = 95
            reduceMotion = true; darkLock = true; disableGestures = true; forceRotate = false; hideBattery = true; showTouches = false
        default:
            animSpeed = 1.0; blurIntensity = 50; cornerRadius = 20; brightness = 75
            fontScale = 1.0; hapticStrength = 50; volumeStep = 5; animationCurve = 5; opacity = 100
            reduceMotion = false; darkLock = false; disableGestures = false; forceRotate = false; hideBattery = false; showTouches = false
        }
    }

    private func randomizeTweaks() {
        animSpeed = Double.random(in: 0.5...2.0)
        blurIntensity = Double.random(in: 0...100)
        cornerRadius = Double.random(in: 0...40)
        brightness = Double.random(in: 30...100)
        fontScale = Double.random(in: 0.8...1.4)
        hapticStrength = Double.random(in: 0...100)
        animationCurve = Double.random(in: 0...10)
        forceRotate = Bool.random()
        showTouches = Bool.random()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        PageTitle(title: "Tweaks", subtitle: "System parameters")

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Presets", icon: "slider.horizontal.3")
                            Picker("Preset", selection: $preset) {
                                Text("Balanced").tag("Balanced")
                                Text("Pro").tag("Pro")
                                Text("Compact").tag("Compact")
                            }
                            .tint(Color.appAccent(accent))
                            .onChange(of: preset) { newValue in applyPreset(newValue) }
                            HStack(spacing: 10) {
                                Button("Randomize") { randomizeTweaks() }
                                Button("Reset") { preset = "Balanced"; applyPreset("Balanced") }
                            }
                            .foregroundStyle(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "System Sliders", icon: "slider.vertical.3")
                            TweakSlider(title: "Animation Speed", value: $animSpeed, range: 0.1...2.0, unit: "x")
                            TweakSlider(title: "UI Blur Intensity", value: $blurIntensity, range: 0...100, unit: "%")
                            TweakSlider(title: "Corner Radius", value: $cornerRadius, range: 0...50, unit: "pt")
                            TweakSlider(title: "Brightness", value: $brightness, range: 0...100, unit: "%")
                            TweakSlider(title: "Font Scale", value: $fontScale, range: 0.8...1.5, unit: "x")
                            TweakSlider(title: "Haptic Strength", value: $hapticStrength, range: 0...100, unit: "%")
                            TweakSlider(title: "Volume Step", value: $volumeStep, range: 1...20, unit: " st")
                            TweakSlider(title: "Animation Curve", value: $animationCurve, range: 0...10, unit: "")
                            TweakSlider(title: "UI Opacity", value: $opacity, range: 0...100, unit: "%")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "System Overrides", icon: "wrench.and.screwdriver.fill")
                            TweakToggle(title: "Force iOS Upgrade", isOn: $forceUpgrade)
                            TweakToggle(title: "Force iOS Downgrade", isOn: $forceDowngrade)
                            TweakToggle(title: "Apple Intelligence Bypass", isOn: $aiOverride)
                            TweakToggle(title: "Force 5G Toggle", isOn: $enable5G)
                            TweakToggle(title: "Dynamic Island", isOn: $dynamicIsland)
                            TweakToggle(title: "Reduce Motion", isOn: $reduceMotion)
                            TweakToggle(title: "Dark Mode Lock", isOn: $darkLock)
                            TweakToggle(title: "Disable Gestures", isOn: $disableGestures)
                            TweakToggle(title: "Force Rotate", isOn: $forceRotate)
                            TweakToggle(title: "Hide Battery", isOn: $hideBattery)
                            TweakToggle(title: "Show Touches", isOn: $showTouches)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Device Profile", icon: "person.crop.circle.badge.questionmark")
                            Picker("iOS Version", selection: $spoofedVersion) {
                                Text("iOS 16.5").tag("iOS 16.5")
                                Text("iOS 17.0").tag("iOS 17.0")
                                Text("iOS 18.0").tag("iOS 18.0")
                                Text("iOS 27.0").tag("iOS 27.0")
                            }
                            .tint(Color.appAccent(accent))
                            Picker("Device Model", selection: $spoofedDevice) {
                                Text("iPhone13,1").tag("iPhone13,1")
                                Text("iPhone16,2").tag("iPhone16,2")
                                Text("iPhone17,1").tag("iPhone17,1")
                                Text("iPad16,3").tag("iPad16,3")
                            }
                            .tint(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Live Preview", icon: "eye.fill")
                            HStack {
                                Text("Animation").foregroundStyle(.gray)
                                Spacer(minLength: 8)
                                Text("\(String(format: "%.1f", animSpeed))x · \(String(format: "%.0f", blurIntensity))% blur")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(Color.appAccent(accent))
                            }
                            HStack {
                                Text("Display").foregroundStyle(.gray)
                                Spacer(minLength: 8)
                                Text("\(String(format: "%.0f", brightness))% · \(String(format: "%.1f", fontScale))x text")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(Color.appAccent(accent))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - File Browser View

struct FileEntry: Identifiable, Hashable {
    let id = UUID()
    var name: String
    let path: String
    let size: Int64
    let kind: String
    let modified: String

    var sizeLabel: String {
        if size < 1024 { return "\(size) B" }
        if size < 1024 * 1024 { return "\(size / 1024) KB" }
        return "\(size / (1024 * 1024)) MB"
    }
}

struct FileBrowserView: View {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_headerSize") private var headerSize: Double = 30
    @AppStorage("settings_headerOffset") private var headerOffset: Double = 20
    @AppStorage("settings_titleWeight") private var weight = "Bold"
    @State private var files: [FileEntry] = []
    @State private var search = ""
    @State private var sort = "Name"
    @State private var kind = "All"
    @State private var selected: FileEntry?

    private var filtered: [FileEntry] {
        var result = files
        if !search.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(search) || $0.path.localizedCaseInsensitiveContains(search) }
        }
        if kind == "Files" { result = result.filter { $0.kind == "File" } }
        if kind == "Folders" { result = result.filter { $0.kind == "Folder" } }
        switch sort {
        case "Size": return result.sorted { $0.size > $1.size }
        case "Date": return result.sorted { $0.modified > $1.modified }
        default: return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("File Browser")
                                    .font(.system(size: headerSize, weight: titleWeight(for: weight)))
                                    .foregroundStyle(.white)
                                Text("\(files.count) items · \(files.filter { $0.kind == "Folder" }.count) folders")
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                            }
                            Spacer(minLength: 0)
                            Button { generateFiles() } label: {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 18))
                                    .foregroundStyle(Color.appAccent(accent))
                                    .frame(width: 40, height: 40)
                                    .background(Color.appSurface(theme))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, headerOffset)

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Tools", icon: "slider.horizontal.3")
                            Picker("Sort", selection: $sort) {
                                Text("Name").tag("Name")
                                Text("Size").tag("Size")
                                Text("Date").tag("Date")
                            }
                            .tint(Color.appAccent(accent))
                            Picker("Kind", selection: $kind) {
                                Text("All").tag("All")
                                Text("Files").tag("Files")
                                Text("Folders").tag("Folders")
                            }
                            .tint(Color.appAccent(accent))
                            HStack(spacing: 10) {
                                Button("Add File") { addFile() }
                                Button("Refresh") { generateFiles() }
                            }
                            .foregroundStyle(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Contents", icon: "folder.fill")
                            if filtered.isEmpty {
                                Text("No files match your search.")
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                                    .frame(maxWidth: .infinity)
                            }
                            ForEach(filtered) { file in
                                Button { selected = file } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: file.kind == "Folder" ? "folder.fill" : "doc.text.fill")
                                            .foregroundStyle(Color.appAccent(accent))
                                            .frame(width: 24)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(file.name).foregroundStyle(.white)
                                            Text(file.path).font(.caption).foregroundStyle(.gray)
                                        }
                                        Spacer(minLength: 0)
                                        Text(file.sizeLabel).font(.caption).foregroundStyle(.gray)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
                .refreshable { generateFiles() }
            }
            .navigationBarHidden(true)
            .searchable(text: $search, prompt: "Search files")
            .sheet(item: $selected) { file in
                FileDetailView(
                    file: file,
                    onDelete: { deleteFile($0) },
                    onRename: { renameFile($0, to: $1) }
                )
            }
            .onAppear {
                if files.isEmpty { generateFiles() }
            }
        }
    }

    private func generateFiles() {
        let folders = ["/System/Library", "/var/mobile", "/var/mobile/Library/Preferences", "/var/containers/Shared/SystemGroup", "/usr/lib", "/Library/LaunchDaemons"]
        let names = ["MobileGestalt.plist", "Preferences.plist", "LaunchServices.plist", "Cache.db", "config.cfg", "session.log", "daemon.plist", "Entitlements.plist", "backup.tar", "registry.db", "settings.json", "token.dat"]
        let folderNames = ["Caches", "Preferences", "Daemons", "Containers", "Extensions", "Logs"]
        var result: [FileEntry] = []
        for _ in 0..<Int.random(in: 10...18) {
            let isFolder = Bool.random()
            let name = isFolder ? folderNames.randomElement()! : names.randomElement()!
            result.append(FileEntry(
                name: name,
                path: folders.randomElement()!,
                size: Int64.random(in: 256...8_000_000),
                kind: isFolder ? "Folder" : "File",
                modified: "\(Int.random(in: 1...28))/11/2026"
            ))
        }
        files = result
    }

    private func addFile() {
        let names = ["notes.txt", "cache.db", "profile.plist", "session.log", "config.json"]
        files.append(FileEntry(
            name: names.randomElement()!,
            path: "/var/mobile/Documents",
            size: Int64.random(in: 128...50_000),
            kind: "File",
            modified: "04/12/2026"
        ))
    }

    private func deleteFile(_ file: FileEntry) {
        files.removeAll { $0.id == file.id }
    }

    private func renameFile(_ file: FileEntry, to name: String) {
        guard let index = files.firstIndex(where: { $0.id == file.id }) else { return }
        files[index].name = name
    }
}

struct FileDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    let file: FileEntry
    let onDelete: (FileEntry) -> Void
    let onRename: (FileEntry, String) -> Void
    @State private var newName = ""
    @State private var editing = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        PageTitle(title: file.name, subtitle: file.kind)
                        VStack(alignment: .leading, spacing: Layout.row) {
                            LabeledContent("Path", value: file.path)
                            LabeledContent("Size", value: file.sizeLabel)
                            LabeledContent("Modified", value: file.modified)
                            LabeledContent("Type", value: file.kind)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Edit", icon: "pencil")
                            if editing {
                                TextField("New name", text: $newName)
                                    .textFieldStyle(.roundedBorder)
                                Button("Save") {
                                    if !newName.isEmpty { onRename(file, newName) }
                                    editing = false
                                }
                                .foregroundStyle(Color.appAccent(accent))
                            } else {
                                HStack(spacing: 10) {
                                    Button("Rename") {
                                        newName = file.name
                                        editing = true
                                    }
                                    Button("Delete") { onDelete(file); dismiss() }
                                }
                                .foregroundStyle(Color.appAccent(accent))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - UI Components

struct TweakSlider: View {
    @AppStorage("settings_accent") private var accent = "Orange"
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).foregroundStyle(.white)
                Spacer(minLength: 8)
                Text("\(String(format: "%.1f", value))\(unit)")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundStyle(Color.appAccent(accent))
            }
            Slider(value: $value, in: range)
                .tint(Color.appAccent(accent))
        }
    }
}

struct TweakToggle: View {
    @AppStorage("settings_accent") private var accent = "Orange"
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(title, isOn: $isOn)
            .tint(Color.appAccent(accent))
            .foregroundStyle(.white)
    }
}

struct FileRow: View {
    @AppStorage("settings_accent") private var accent = "Orange"
    let icon: String
    let name: String
    let path: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.appAccent(accent))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).foregroundStyle(.white)
                Text(path).font(.caption).foregroundStyle(.gray)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - App Icon Section

struct AppIconSection: View {
    @AppStorage("settings_accent") private var accent = "Orange"
    @State private var currentIcon = UIApplication.shared.alternateIconName ?? "Default"
    @State private var iconError = ""
    private let options = ["Default", "White", "Sun", "Blue", "Purple", "Red"]

    var body: some View {
        Section("App Icon") {
            ForEach(options, id: \.self) { name in
                iconButton(name)
            }
            if !iconError.isEmpty {
                Text(iconError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }

    private func iconButton(_ name: String) -> some View {
        Button { changeIcon(to: name) } label: {
            HStack {
                Image(systemName: currentIcon == name ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(Color.appAccent(accent))
                Text(name)
            }
        }
    }

    private func changeIcon(to name: String) {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        let value: String? = name == "Default" ? nil : "Icon" + name
        UIApplication.shared.setAlternateIconName(value) { error in
            DispatchQueue.main.async {
                if let error = error {
                    iconError = error.localizedDescription
                } else {
                    currentIcon = name
                    iconError = ""
                }
            }
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_textSize") private var textSize = "Standard"
    @AppStorage("settings_cardRadius") private var cardRadius: Double = 20
    @AppStorage("settings_compactCards") private var compactCards = false
    @AppStorage("settings_haptics") private var haptics = false
    @AppStorage("settings_debugMode") private var debugMode = false
    @AppStorage("settings_showLogs") private var showLogs = true
    @AppStorage("settings_showRespring") private var showRespring = true
    @AppStorage("settings_showTweaks") private var showTweaks = true
    @AppStorage("settings_showFiles") private var showFiles = true
    @AppStorage("settings_showAdvanced") private var showAdvanced = true
    @AppStorage("settings_showExploits") private var showExploits = true
    @AppStorage("settings_showFlags") private var showFlags = true
    @AppStorage("settings_headerSize") private var headerSize: Double = 30
    @AppStorage("settings_titleDesign") private var titleDesign = "Default"
    @AppStorage("settings_headerOffset") private var headerOffset: Double = 20
    @AppStorage("settings_titleWeight") private var titleWeightName = "Bold"
    @AppStorage("settings_cardBorder") private var cardBorder = false
    @AppStorage("settings_borderWidth") private var borderWidth: Double = 1
    @AppStorage("settings_cardShadow") private var cardShadow = false
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()

                Form {
                    Section("Appearance") {
                        Picker("Theme", selection: $theme) {
                            Text("Dark").tag("Dark")
                            Text("OLED Black").tag("OLED Black")
                            Text("Graphite").tag("Graphite")
                            Text("Midnight").tag("Midnight")
                            Text("Ocean").tag("Ocean")
                            Text("Forest").tag("Forest")
                            Text("Sunset").tag("Sunset")
                            Text("Neon").tag("Neon")
                            Text("Rose").tag("Rose")
                        }
                        Picker("Accent Color", selection: $accent) {
                            Text("Orange").tag("Orange")
                            Text("Blue").tag("Blue")
                            Text("Green").tag("Green")
                            Text("Pink").tag("Pink")
                            Text("Purple").tag("Purple")
                            Text("Red").tag("Red")
                            Text("Yellow").tag("Yellow")
                            Text("Mint").tag("Mint")
                            Text("Teal").tag("Teal")
                            Text("Indigo").tag("Indigo")
                            Text("Brown").tag("Brown")
                        }
                        Picker("Text Size", selection: $textSize) {
                            Text("Compact").tag("Compact")
                            Text("Standard").tag("Standard")
                            Text("Large").tag("Large")
                            Text("Extra Large").tag("Extra Large")
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Card Corner Radius")
                                Spacer(minLength: 8)
                                Text("\(Int(cardRadius)) pt")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $cardRadius, in: 0...32, step: 1)
                                .tint(Color.appAccent(accent))
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Header Size")
                                Spacer(minLength: 8)
                                Text("\(Int(headerSize)) pt")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $headerSize, in: 24...40, step: 1)
                                .tint(Color.appAccent(accent))
                        }
                        Picker("Title Style", selection: $titleDesign) {
                            Text("Default").tag("Default")
                            Text("Rounded").tag("Rounded")
                            Text("Monospaced").tag("Monospaced")
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Header Offset")
                                Spacer(minLength: 8)
                                Text("\(Int(headerOffset)) pt")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $headerOffset, in: 0...120, step: 1)
                                .tint(Color.appAccent(accent))
                        }
                        Picker("Title Weight", selection: $titleWeightName) {
                            Text("Regular").tag("Regular")
                            Text("Bold").tag("Bold")
                            Text("Semibold").tag("Semibold")
                            Text("Black").tag("Black")
                        }
                        Toggle("Card Borders", isOn: $cardBorder)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Border Width")
                                Spacer(minLength: 8)
                                Text("\(String(format: "%.1f", borderWidth)) pt")
                                    .font(.system(.subheadline, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $borderWidth, in: 0...4, step: 0.5)
                                .tint(Color.appAccent(accent))
                        }
                        Toggle("Card Shadows", isOn: $cardShadow)
                        Toggle("Compact Cards", isOn: $compactCards)
                        Toggle("Haptic Feedback", isOn: $haptics)
                    }

                    AppIconSection()

                    Section("Home Screen") {
                        Toggle("Show Logs", isOn: $showLogs)
                        Toggle("Show Respring", isOn: $showRespring)
                    }

                    Section("Tabs") {
                        Toggle("Tweaks", isOn: $showTweaks)
                        Toggle("File Browser", isOn: $showFiles)
                        Toggle("Advanced", isOn: $showAdvanced)
                        Toggle("Exploits", isOn: $showExploits)
                        Toggle("Flags", isOn: $showFlags)
                    }

                    Section("Advanced") {
                        Toggle("Debug Mode", isOn: $debugMode)
                        Button("Restore Defaults") { restoreDefaults() }
                            .foregroundStyle(.red)
                    }

                    Section("About") {
                        LabeledContent("Version", value: "0.2.1")
                        LabeledContent("Engine", value: "PaleLamp Core")
                        LabeledContent("Device", value: UIDevice.current.model)
                        LabeledContent("iOS", value: UIDevice.current.systemVersion)
                        if debugMode {
                            LabeledContent("Build", value: "release")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .tint(Color.appAccent(accent))
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func restoreDefaults() {
        theme = "Dark"
        accent = "Orange"
        textSize = "Standard"
        cardRadius = 20
        compactCards = false
        haptics = false
        debugMode = false
        showLogs = true
        showRespring = true
        showTweaks = true
        showFiles = true
        showAdvanced = true
        showExploits = true
        showFlags = true
        headerSize = 30
        titleDesign = "Default"
        headerOffset = 20
        titleWeightName = "Bold"
        cardBorder = false
        borderWidth = 1
        cardShadow = false
        UIApplication.shared.setAlternateIconName(nil) { _ in }
    }
}

// MARK: - Advanced View

struct AdvancedView: View {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("adv_perfMode") private var perfMode = false
    @AppStorage("adv_batterySaver") private var batterySaver = false
    @AppStorage("adv_gpuBoost") private var gpuBoost = false
    @AppStorage("adv_refreshRate") private var refreshRate: Double = 60.0
    @AppStorage("adv_brightness") private var brightness: Double = 75.0
    @AppStorage("adv_volumeBoost") private var volumeBoost: Double = 100.0
    @AppStorage("adv_trueTone") private var trueTone = false
    @AppStorage("adv_hideHomeBar") private var hideHomeBar = false
    @AppStorage("adv_spatialAudio") private var spatialAudio = false
    @AppStorage("adv_wifiBoost") private var wifiBoost = false
    @AppStorage("adv_bluetoothBoost") private var bluetoothBoost = false
    @AppStorage("adv_screenRecord") private var screenRecord = false
    @AppStorage("adv_lowPower") private var lowPower = false
    @AppStorage("adv_profile") private var profile = "Balanced"
    @AppStorage("adv_airplane") private var airplane = false
    @AppStorage("adv_hotspot") private var hotspot = false
    @AppStorage("adv_nfc") private var nfc = false
    @AppStorage("adv_flashlight") private var flashlight = false
    @AppStorage("adv_silent") private var silent = false
    @AppStorage("adv_orientationLock") private var orientationLock = false
    @AppStorage("adv_timeout") private var timeout: Double = 30.0
    @AppStorage("adv_cacheSize") private var cacheSize: Double = 128.0
    @AppStorage("adv_cpuLimit") private var cpuLimit: Double = 80.0

    private var activeCount: Int {
        [perfMode, batterySaver, gpuBoost, trueTone, hideHomeBar, spatialAudio, wifiBoost, bluetoothBoost, screenRecord, lowPower, airplane, hotspot, nfc, flashlight, silent, orientationLock].filter { $0 }.count
    }

    private func applyProfile(_ name: String) {
        switch name {
        case "Power Saver":
            perfMode = false; batterySaver = true; gpuBoost = false; refreshRate = 30
            brightness = 50; timeout = 15; cpuLimit = 50; lowPower = true
        case "Performance":
            perfMode = true; batterySaver = false; gpuBoost = true; refreshRate = 120
            brightness = 100; timeout = 120; cpuLimit = 100; lowPower = false
        default:
            perfMode = false; batterySaver = false; gpuBoost = false; refreshRate = 60
            brightness = 75; timeout = 30; cpuLimit = 80; lowPower = false
        }
    }

    private func resetAdvanced() {
        profile = "Balanced"
        applyProfile("Balanced")
        trueTone = false; hideHomeBar = false; spatialAudio = false
        wifiBoost = false; bluetoothBoost = false; screenRecord = false
        airplane = false; hotspot = false; nfc = false; flashlight = false
        silent = false; orientationLock = false; cacheSize = 128; volumeBoost = 100
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        PageTitle(title: "Advanced", subtitle: "System modules")
                        HStack(spacing: 12) {
                            Image(systemName: "bolt.fill")
                                .font(.title2)
                                .foregroundStyle(Color.appAccent(accent))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(activeCount) modules active").foregroundStyle(.white)
                                Text("PaleLamp engine ready").font(.caption).foregroundStyle(.gray)
                            }
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Profiles", icon: "gauge.high")
                            Picker("Profile", selection: $profile) {
                                Text("Power Saver").tag("Power Saver")
                                Text("Balanced").tag("Balanced")
                                Text("Performance").tag("Performance")
                            }
                            .tint(Color.appAccent(accent))
                            .onChange(of: profile) { newValue in applyProfile(newValue) }
                            Button("Reset Advanced") { resetAdvanced() }
                                .foregroundStyle(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Performance", icon: "cpu.fill")
                            TweakToggle(title: "Performance Mode", isOn: $perfMode)
                            TweakToggle(title: "Battery Saver", isOn: $batterySaver)
                            TweakToggle(title: "GPU Boost", isOn: $gpuBoost)
                            TweakSlider(title: "Refresh Rate", value: $refreshRate, range: 30...120, unit: " Hz")
                            TweakSlider(title: "CPU Limit", value: $cpuLimit, range: 20...100, unit: "%")
                            TweakSlider(title: "Screen Timeout", value: $timeout, range: 10...300, unit: " s")
                            TweakSlider(title: "Cache Size", value: $cacheSize, range: 32...1024, unit: " MB")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Display & Audio", icon: "speaker.wave.3.fill")
                            TweakSlider(title: "Brightness", value: $brightness, range: 0...100, unit: "%")
                            TweakSlider(title: "Volume Boost", value: $volumeBoost, range: 50...200, unit: "%")
                            TweakToggle(title: "True Tone", isOn: $trueTone)
                            TweakToggle(title: "Hide Home Bar", isOn: $hideHomeBar)
                            TweakToggle(title: "Spatial Audio", isOn: $spatialAudio)
                            TweakToggle(title: "Silent Mode", isOn: $silent)
                            TweakToggle(title: "Orientation Lock", isOn: $orientationLock)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Connectivity", icon: "antenna.radiowaves.left.and.right")
                            TweakToggle(title: "Wi-Fi Boost", isOn: $wifiBoost)
                            TweakToggle(title: "Bluetooth Boost", isOn: $bluetoothBoost)
                            TweakToggle(title: "Airplane Mode", isOn: $airplane)
                            TweakToggle(title: "Hotspot", isOn: $hotspot)
                            TweakToggle(title: "NFC", isOn: $nfc)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "System", icon: "gearshape.2.fill")
                            TweakToggle(title: "Screen Recording", isOn: $screenRecord)
                            TweakToggle(title: "Low Power Mode", isOn: $lowPower)
                            TweakToggle(title: "Flashlight", isOn: $flashlight)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Exploits View

struct ExploitModule: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let icon: String
}

struct ExploitsView: View {
    @EnvironmentObject var manager: RespringManager
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_haptics") private var haptics = false
    @State private var statuses: [String: String] = [:]
    @State private var query = ""

    private let modules: [ExploitModule] = [
        ExploitModule(name: "Kernel Patch", detail: "Read/write access to kernel memory", icon: "cpu.fill"),
        ExploitModule(name: "Sandbox Escape", detail: "Relax container restrictions", icon: "lock.open.fill"),
        ExploitModule(name: "PAC Bypass", detail: "Pointer authentication handling", icon: "hand.raised.fill"),
        ExploitModule(name: "AMFI Override", detail: "Code signing enforcement control", icon: "checkmark.seal.fill"),
        ExploitModule(name: "Root Bridge", detail: "Privileged bridge for helpers", icon: "figure.walk"),
        ExploitModule(name: "Flow Bypass", detail: "Library validation control", icon: "shield.lefthalf.filled"),
        ExploitModule(name: "Kernel R/W", detail: "Unsafe memory primitives", icon: "memorychip.fill"),
        ExploitModule(name: "Entitlements Fix", detail: "Entitlement database patching", icon: "doc.badge.gearshape.fill"),
        ExploitModule(name: "dyld Shared Cache", detail: "Dynamic linker cache remap", icon: "link.circle.fill"),
        ExploitModule(name: "Task Swap", detail: "Mach task port exchange", icon: "arrow.left.arrow.right.circle.fill"),
        ExploitModule(name: "Seatbelt Profile", detail: "Sandbox profile override", icon: "seatbelt.fill")
    ]

    private var filteredModules: [ExploitModule] {
        guard !query.isEmpty else { return modules }
        return modules.filter { $0.name.localizedCaseInsensitiveContains(query) || $0.detail.localizedCaseInsensitiveContains(query) }
    }

    private var loadedCount: Int {
        modules.filter { statuses[$0.name] == "Loaded" }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        PageTitle(title: "Exploits", subtitle: "Available modules")

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Overview", icon: "chart.bar.fill")
                            HStack(spacing: 12) {
                                VStack(spacing: 4) {
                                    Text("\(loadedCount)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Loaded").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                VStack(spacing: 4) {
                                    Text("\(modules.count)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Modules").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            HStack(spacing: 10) {
                                Button("Run All") {
                                    if haptics { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
                                    for module in modules { statuses[module.name] = "Loaded" }
                                    manager.addLog("[*] All modules loaded")
                                }
                                Button("Reset") { statuses.removeAll() }
                            }
                            .foregroundStyle(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Modules", icon: "bolt.shield.fill")
                            TextField("Search modules", text: $query)
                                .textFieldStyle(.roundedBorder)
                            if filteredModules.isEmpty {
                                Text("No modules match your search.")
                                    .font(.subheadline)
                                    .foregroundStyle(.gray)
                                    .frame(maxWidth: .infinity)
                            }
                            ForEach(filteredModules) { module in
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(spacing: 12) {
                                        Image(systemName: module.icon)
                                            .font(.title3)
                                            .foregroundStyle(Color.appAccent(accent))
                                            .frame(width: 28)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(module.name).font(.headline).foregroundStyle(.white)
                                            Text(module.detail).font(.caption).foregroundStyle(.gray)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    HStack(spacing: 10) {
                                        Text(statuses[module.name] ?? "Idle")
                                            .font(.caption.monospaced())
                                            .foregroundStyle((statuses[module.name] ?? "Idle") == "Loaded" ? Color.appAccent(accent) : .gray)
                                        Spacer(minLength: 0)
                                        Button("Run") {
                                            if haptics { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
                                            withAnimation { statuses[module.name] = "Loaded" }
                                            manager.addLog("[*] \(module.name) loaded")
                                        }
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Color.appAccent(accent))
                                        Button("Stop") { statuses[module.name] = "Idle" }
                                            .font(.subheadline)
                                            .foregroundStyle(.gray)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 6)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Flags View

struct FlagsView: View {
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @AppStorage("settings_haptics") private var haptics = false
    @AppStorage("flag_taskAllow") private var taskAllow = false
    @AppStorage("flag_csEnforcement") private var csEnforcement = false
    @AppStorage("flag_amfi") private var amfi = false
    @AppStorage("flag_taskForPid") private var taskForPid = false
    @AppStorage("flag_debug") private var debug = false
    @AppStorage("flag_verbose") private var verbose = false
    @AppStorage("flag_hv") private var hv = false
    @AppStorage("flag_numa") private var numa = false
    @AppStorage("flag_iokit") private var iokit = false
    @AppStorage("flag_custom") private var customRaw = ""
    @AppStorage("flag_preset") private var preset = "Default"
    @State private var newFlag = ""
    @State private var copied = false

    private var customFlags: [String] {
        customRaw.split(separator: ",").map(String.init).filter { !$0.isEmpty }
    }

    private var builtInFlags: [String] {
        var result: [String] = []
        if taskAllow { result.append("get-task-allow") }
        if csEnforcement { result.append("cs_enforcement_disable=1") }
        if amfi { result.append("amfi_get_out_of_my_way=1") }
        if taskForPid { result.append("task_for_pid-allow") }
        if debug { result.append("debug.allowed=1") }
        if verbose { result.append("kern.verbose=1") }
        if hv { result.append("kern.hv_vmm_present=1") }
        if numa { result.append("vm.numa=1") }
        if iokit { result.append("iokit.verbose=1") }
        return result
    }

    private var allFlags: [String] { builtInFlags + customFlags }

    private func applyPreset(_ name: String) {
        taskAllow = false; csEnforcement = false; amfi = false; taskForPid = false
        debug = false; verbose = false; hv = false; numa = false; iokit = false
        customRaw = ""
        switch name {
        case "Developer":
            taskAllow = true; taskForPid = true; debug = true
        case "Debug":
            debug = true; verbose = true; iokit = true; hv = true
        default:
            break
        }
    }

    private func clearAll() {
        preset = "Default"
        applyPreset("Default")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: Layout.section) {
                        PageTitle(title: "Flags", subtitle: "Boot arguments")

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Overview", icon: "chart.bar.fill")
                            HStack(spacing: 12) {
                                VStack(spacing: 4) {
                                    Text("\(allFlags.count)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Active").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                VStack(spacing: 4) {
                                    Text("\(customFlags.count)").font(.title2.bold()).foregroundStyle(.white)
                                    Text("Custom").font(.caption).foregroundStyle(.gray)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            HStack(spacing: 10) {
                                Button("Copy") {
                                    if haptics { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                                    UIPasteboard.general.string = allFlags.joined(separator: " ")
                                    copied = true
                                }
                                Button("Clear All") { clearAll() }
                            }
                            .foregroundStyle(Color.appAccent(accent))
                            if copied {
                                Text("Copied to clipboard")
                                    .font(.caption)
                                    .foregroundStyle(Color.appAccent(accent))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Presets", icon: "slider.horizontal.3")
                            Picker("Preset", selection: $preset) {
                                Text("Default").tag("Default")
                                Text("Developer").tag("Developer")
                                Text("Debug").tag("Debug")
                            }
                            .tint(Color.appAccent(accent))
                            .onChange(of: preset) { newValue in applyPreset(newValue) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Boot Flags", icon: "flag.fill")
                            TweakToggle(title: "Task Allow", isOn: $taskAllow)
                            TweakToggle(title: "Code Signing", isOn: $csEnforcement)
                            TweakToggle(title: "AMFI", isOn: $amfi)
                            TweakToggle(title: "Task For PID", isOn: $taskForPid)
                            TweakToggle(title: "Debug Allowed", isOn: $debug)
                            TweakToggle(title: "Kernel Verbose", isOn: $verbose)
                            TweakToggle(title: "Hypervisor", isOn: $hv)
                            TweakToggle(title: "NUMA", isOn: $numa)
                            TweakToggle(title: "IOKit Verbose", isOn: $iokit)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Custom Flags", icon: "plus.circle.fill")
                            HStack(spacing: 10) {
                                TextField("flag=value", text: $newFlag)
                                    .textFieldStyle(.roundedBorder)
                                Button {
                                    let value = newFlag.trimmingCharacters(in: .whitespacesAndNewlines)
                                    guard !value.isEmpty else { return }
                                    if haptics { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                                    var all = customFlags
                                    all.append(value)
                                    customRaw = all.joined(separator: ",")
                                    newFlag = ""
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(Color.appAccent(accent))
                                }
                                .buttonStyle(.plain)
                            }
                            ForEach(customFlags, id: \.self) { flag in
                                HStack(spacing: 8) {
                                    Text(flag)
                                        .font(.system(.subheadline, design: .monospaced))
                                        .foregroundStyle(.white)
                                    Spacer(minLength: 0)
                                    Button {
                                        customRaw = customFlags.filter { $0 != flag }.joined(separator: ",")
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.gray)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            Button("Generate Set") {
                                if haptics { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
                                let pool = ["vm.numa", "debug.allowed", "kern.hv_vmm_present=1", "cs.enforcement=0", "amfi.verbose=1", "iokit.verbose=1"]
                                customRaw = (0..<4).compactMap { _ in pool.randomElement() }.joined(separator: ",")
                            }
                            .foregroundStyle(Color.appAccent(accent))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: Layout.row) {
                            SectionHeader(title: "Active", icon: "checkmark.circle.fill")
                            if allFlags.isEmpty {
                                Text("No flags enabled").font(.subheadline).foregroundStyle(.gray)
                            } else {
                                ForEach(allFlags, id: \.self) { flag in
                                    Text(flag)
                                        .font(.system(.subheadline, design: .monospaced))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, Layout.bottom)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarHidden(true)
        }
    }
}


// MARK: - Gate View

private enum AccessSecret {
    // Characters are stored as scalar values so the plain key never appears in the source.
    static let key: String = String([73, 76, 111, 118, 101, 80, 97, 108, 101, 76, 97, 109, 112].map { Character(UnicodeScalar($0)!) })
}

struct GateView: View {
    @EnvironmentObject var manager: RespringManager
    @Binding var unlocked: Bool
    @AppStorage("settings_theme") private var theme = "Dark"
    @AppStorage("settings_accent") private var accent = "Orange"
    @State private var showKeyPrompt = false
    @State private var keyInput = ""
    @State private var showError = false
    @State private var showWhy = false

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Device").foregroundStyle(.gray)
                Spacer(minLength: 8)
                Text(UIDevice.current.model).foregroundStyle(.white)
            }
            Divider().overlay(Color.gray.opacity(0.3))
            HStack {
                Text("iOS Version").foregroundStyle(.gray)
                Spacer(minLength: 8)
                Text(UIDevice.current.systemVersion).foregroundStyle(.white)
            }
            Divider().overlay(Color.gray.opacity(0.3))
            VStack(alignment: .leading, spacing: 4) {
                Text("Supported Versions").foregroundStyle(.gray)
                Text("iOS 26 – iOS 27.2.1 beta 2")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.appAccent(accent))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
        .cardEntrance()
    }

    var body: some View {
        ZStack {
            Color.appBackground(theme).ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer(minLength: 20)

                ZStack {
                    Circle()
                        .fill(Color.appSurface(theme))
                        .frame(width: 100, height: 100)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundStyle(Color.appAccent(accent))
                        .accessibilityLabel("Locked")
                }

                VStack(spacing: 8) {
                    Text("Unsupported Device")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Text("This device or iOS version is not supported by PaleLamp.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                infoCard

                HStack(spacing: 20) {
                    Button { showKeyPrompt = true } label: {
                        Text("Have a developper key ?")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.blue)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Have a developer key?")

                    Button { showWhy = true } label: {
                        Text("Why ?")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.blue)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Why is this device unsupported?")
                }

                Spacer(minLength: 20)

                Text("\(UIDevice.current.model) · iOS \(UIDevice.current.systemVersion)")
                    .font(.caption)
                    .foregroundStyle(.gray)
                Text("PaleLamp · 0.2.1")
                    .font(.caption2)
                    .foregroundStyle(.gray.opacity(0.7))
            }
            .padding(.horizontal, Layout.page)
            .padding(.bottom, 24)
        }
        .alert("Developer Access", isPresented: $showKeyPrompt) {
            SecureField("Key", text: $keyInput)
                .textInputAutocapitalization(.never)
            Button("Cancel", role: .cancel) { keyInput = "" }
            Button("Continue") { submitKey() }
        } message: {
            Text("Enter your developer key to continue.")
        }
        .alert("Access Denied", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("The key was not accepted. Try again.")
        }
        .sheet(isPresented: $showWhy) {
            WhySheet()
        }
    }

    private func submitKey() {
        if keyInput == AccessSecret.key {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            unlocked = true
        } else {
            keyInput = ""
            showError = true
        }
    }
}


// MARK: - Why Sheet

struct WhySheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("settings_theme") private var theme = "Dark"

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground(theme).ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack(spacing: 12) {
                            Image(systemName: "questionmark.circle.fill")
                                .font(.title)
                                .foregroundStyle(.blue)
                            Text("Why is my device unsupported?")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Text("We are actively working to bring PaleLamp to more devices and more iOS versions.")
                            Text("Your phone model or iOS version may not match the supported range shown on the previous screen.")
                            Text("Some modules may not be able to read or write the required memory on your device.")
                            Text("Developer options may need to be enabled before the app can continue.")
                        }
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Detected device").font(.caption).foregroundStyle(.gray)
                            Text("\(UIDevice.current.model) · iOS \(UIDevice.current.systemVersion)")
                                .font(.system(.subheadline, design: .monospaced))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("If you think this is an error, contact us!")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)
                            Link("Open an issue on GitHub", destination: URL(string: "https://github.com/vbtzxh/PaleLamp/issues")!)
                                .font(.subheadline)
                                .foregroundStyle(.blue)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .appCard()
                    }
                    .padding(.horizontal, Layout.page)
                    .padding(.bottom, 32)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Why?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}


// MARK: - Entrance Animation

struct CardEntrance: ViewModifier {
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : 10)
            .onAppear {
                withAnimation(.easeOut(duration: 0.35)) { shown = true }
            }
    }
}

extension View {
    func cardEntrance() -> some View {
        modifier(CardEntrance())
    }
}
