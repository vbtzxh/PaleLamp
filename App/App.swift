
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
    @AppStorage("accentColor") private var accentColor = "Blue"
    @State private var showSettings = false

    private var tint: Color {
        switch accentColor {
        case "Purple": return .purple
        case "Red": return .red
        case "Green": return .green
        case "Orange": return .orange
        case "Pink": return .pink
        default: return .blue
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 22) {

                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Respring")
                                    .font(.largeTitle.bold())

                                Text("Jailbreak Utilities")
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Button {
                                showSettings = true
                            } label: {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 19))
                                    .foregroundStyle(tint)
                                    .frame(width: 46, height: 46)
                                    .background(.regularMaterial)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                            }
                        }

                        // Console
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Image(systemName: "terminal")
                                    .foregroundStyle(tint)

                                Text("Console")
                                    .font(.headline)

                                Spacer()

                                Circle()
                                    .fill(.green)
                                    .frame(width: 8, height: 8)

                                Text("READY")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }

                            Divider()

                            VStack(alignment: .leading, spacing: 8) {
                                Text("FakeJailbreak Console")
                                    .foregroundStyle(tint)

                                Text("System initialized.")
                                    .foregroundStyle(.green)

                                Text("Waiting for commands...")
                                    .foregroundStyle(.white.opacity(0.7))

                                Text("> _")
                                    .foregroundStyle(tint)
                            }
                            .font(.system(size: 12, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .frame(height: 175, alignment: .topLeading)
                        }
                        .padding(17)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                        // Respring button
                        VStack(spacing: 13) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 30))
                                .foregroundStyle(tint)

                            Text("Respring")
                                .font(.title3.bold())

                            Text("Restart the simulated interface.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Button {
                                // FakeRespring.swift integration
                                // Insert its actual function call here.
                            } label: {
                                Label("Respring", systemImage: "arrow.clockwise")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(tint)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity)
                        .background(Color(uiColor: .secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                        Text("FakeJailbreak • Version 1.0")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    List {
                        Section("Appearance") {
                            Picker("Accent Color", selection: $accentColor) {
                                ForEach(
                                    ["Blue", "Purple", "Red", "Green", "Orange", "Pink"],
                                    id: \.self
                                ) { color in
                                    Text(color).tag(color)
                                }
                            }
                        }

                        Section("Information") {
                            LabeledContent("Version", value: "1.0")
                        }
                    }
                    .navigationTitle("Settings")
                    .navigationBarTitleDisplayMode(.inline)
                }
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
        }
        .tint(tint)
    }
}
