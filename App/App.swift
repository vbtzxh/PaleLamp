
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
//  respring.swift
//  neospring
//
//  Respring.swift: easy respring on all iOS versions (probably).
//  Web approach developed by @neonmodder123, implemented in Swift here by @skadz108.
//  4/9/26, https://jailbreak.party

import Foundation
import SwiftUI
import UIKit
import WebKit

let respringdoc = """
<!DOCTYPE html>
<html>
    <body>
        <!--  big credit to @neonmodder123  -->
        <iframe id="frame" srcdoc="" sandbox="allow-forms allow-modals allow-orientation-lock allow-pointer-lock allow-popups allow-presentation allow-scripts"></iframe>
        <script>
            const frame = document.getElementById('frame');
            const funfun = `
                <html>
                <body>
                    <script>
                        const container = document.createElement('div');
                        container.style.cssText = 'perspective: 1px; perspective-origin: 9999999% 9999999%;';
                        document.body.appendChild(container);
    
                        for (let i = 0; i < 500; i++) {
                            let d = document.createElement('div');
                            d.style.cssText = 'position: absolute; width: 100vw; height: 100vh; backdrop-filter: blur(100px); -webkit-backdrop-filter: blur(100px); transform: translate3d(100000px, 100000px, ' + i + 'px) rotateY(90deg);';
                            container.appendChild(d);
                        }
    
                        setInterval(() => {
                            navigator.share({ title: 'R', text: 'R'.repeat(100000) }).catch(() => {});
                            let x = new Uint8Array(1024 * 1024 * 10);
                            crypto.getRandomValues(x);
                        }, 0);
                    <\\/script>
                </body>
                </html>
            `;
    
            frame.srcdoc = funfun;
        </script>
    </body>
</html>
"""

struct RespringView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        WKWebpagePreferences().allowsContentJavaScript = true
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        webView.loadHTMLString(respringdoc, baseURL: nil)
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
