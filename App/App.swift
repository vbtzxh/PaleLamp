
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

    // MARK: - Settings

    @AppStorage("accentColor") private var accentColor = "Orange"
    @State private var showSettings = false

    // MARK: - Console

    @State private var logs: [String] = [
        "[INFO] FakeJailbreak initialized.",
        "[INFO] Ready."
    ]

    // MARK: - Accent Color

    private var tint: Color {
        switch accentColor {
        case "Blue": return .blue
        case "Purple": return .purple
        case "Red": return .red
        case "Green": return .green
        case "Pink": return .pink
        default: return .orange
        }
    }

    var body: some View {
        NavigationStack {
            List {

                // MARK: - Console Section

                Section("Console") {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(logs.indices, id: \.self) { index in
                                Text(logs[index])
                                    .font(.system(
                                        size: 12,
                                        design: .monospaced
                                    ))
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .leading
                                    )
                            }
                        }
                    }
                    .frame(height: 180)
                }

                // MARK: - Actions Section

                Section("Actions") {

                    Button {
                        respringAction()
                    } label: {
                        Label("Respring", systemImage: "arrow.clockwise")
                    }
                    .tint(tint)
                }
            }
            .navigationTitle("FakeJailbreak")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                settingsView
            }
        }
        .tint(tint)
    }

    // MARK: - RESPRING BUTTON FUNCTION
    // PUT YOUR RESPRING CODE HERE

    private func respringAction() {

        //
//  neospring.swift
//  neospring
//
//  Created by ruter on 12.06.26.
//
@main
struct neospring: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var respring = false
    
    var body: some View {
        VStack {
            ProgressView()
        }
        .overlay {
            if respring {
                RespringView()
                    .brightness(-1.0)
                    .ignoresSafeArea()
            }
        }
        .task {
            try? await Task.sleep(for: .milliseconds(250))
            respring = true
        }
    }
}

    }

    // MARK: - Console Helper

    private func addLog(_ message: String) {
        logs.append(message)
    }

    // MARK: - Settings Popup

    private var settingsView: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Accent Color", selection: $accentColor) {
                        ForEach(
                            ["Orange", "Blue", "Purple", "Red", "Green", "Pink"],
                            id: \.self
                        ) { color in
                            Text(color)
                        }
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Application", value: "FakeJailbreak")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }
}
