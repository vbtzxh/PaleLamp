
import SwiftUI

@main
struct FakeJailbreakApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @AppStorage("accentColor") private var accentColor = "Orange"

    @State private var showSettings = false
    @State private var selectedTab = "Home"

    @State private var logs = [
        "[*] FakeJailbreak v1.0 (Release)",
        "[*] Application initialized.",
        "[*] Ready."
    ]

    private var tint: Color {
        switch accentColor {
        case "Blue": return .blue
        case "Purple": return .purple
        case "Red": return .red
        case "Green": return .green
        case "Pink": return .pink
        case "Orange": return .orange
        default: return .orange
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {

                // Top settings button
                HStack {
                    Spacer()

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                            .frame(width: 62, height: 62)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 25)
                .padding(.top, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {

                        // App title
                        Text("FakeJailbreak")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.top, 30)

                        // Console section
                        VStack(alignment: .leading, spacing: 18) {

                            Label("Console", systemImage: "terminal")
                                .font(.system(size: 19, weight: .bold))
                                .foregroundStyle(.gray)

                            ScrollView {
                                VStack(alignment: .leading, spacing: 7) {
                                    ForEach(Array(logs.enumerated()), id: \.offset) { _, log in
                                        Text(log)
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                                .font(.system(size: 14, design: .monospaced))
                                .padding(18)
                            }
                            .frame(height: 275)
                            .background(Color(white: 0.16))
                            .clipShape(RoundedRectangle(cornerRadius: 28))
                        }

                        // Actions section
                        VStack(alignment: .leading, spacing: 18) {

                            Label("Actions", systemImage: "gearshape")
                                .font(.system(size: 19, weight: .bold))
                                .foregroundStyle(.gray)

                            Button {
                                logs.append("[*] Respring requested.")
                                logs.append("[*] Waiting for implementation...")
                            } label: {
                                HStack {
                                    Text("Respring")
                                        .font(.system(size: 19, weight: .semibold))
                                        .foregroundStyle(tint)

                                    Spacer()
                                }
                                .padding(.horizontal, 25)
                                .frame(height: 85)
                                .background(Color(white: 0.12))
                                .clipShape(Capsule())
                            }
                        }

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 25)
                }

                // Bottom navigation
                HStack(spacing: 0) {
                    tabButton("Home", icon: "house.fill")
                    tabButton("Tweaks", icon: "wrench.and.screwdriver.fill")
                    tabButton("File Browser", icon: "folder.fill")
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(0.12), lineWidth: 1)
                }
                .padding(.horizontal, 35)
                .padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
        .tint(tint)
        .sheet(isPresented: $showSettings) {
            settingsView
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    // Navigation buttons
    private func tabButton(_ title: String, icon: String) -> some View {
        Button {
            selectedTab = title
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 25, weight: .semibold))

                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(selectedTab == title ? tint : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                if selectedTab == title {
                    Capsule()
                        .fill(.black.opacity(0.55))
                }
            }
        }
    }

    // Settings
    private var settingsView: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Picker("Accent Color", selection: $accentColor) {
                        ForEach(
                            ["Orange", "Blue", "Purple", "Red", "Green", "Pink"],
                            id: \.self
                        ) { color in
                            Text(color).tag(color)
                        }
                    }
                }

                Section("Application") {
                    LabeledContent("Name", value: "FakeJailbreak")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }
}
