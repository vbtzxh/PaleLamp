import SwiftUI
import UIKit
import WebKit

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
                                    .font(.system(size: 12, design: .monospaced))
                                    .frame(maxWidth: .infinity, alignment: .leading)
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

    private func respringAction() {
        addLog("[INFO] Respring triggered.")

        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow }) else {
            addLog("[ERROR] No key window found.")
            return
        }

        let webView = WKWebView(frame: window.bounds)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(webView)

        // Le HTML avec l'iframe et le payload respring
        // On échappe les backticks et on remplace les \ par \\ pour Swift
        let html = """
        <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>WebRespring</title>
            <style>
                body {
                    background: #000;
                    margin: 0;
                }
                #respring-iframe {
                    position: fixed;
                    top: 0;
                    left: 0;
                    width: 1px;
                    height: 1px;
                    border: none;
                    opacity: 0.05;
                    pointer-events: none;
                }
            </style>
        </head>
        <body>

            <iframe id="respring-iframe" 
                sandbox="allow-forms allow-modals allow-scripts allow-same-origin">
            </iframe>

            <script>
                window.onload = function() {
                    const frame = document.getElementById('respring-iframe');
                    const respringScript = `
                        <html>
                        <body style="margin:0; overflow:hidden;">
                            <script>
                                const container = document.createElement('div');
                                container.style.cssText = 'perspective: 1px; perspective-origin: 9999999% 9999999%;';
                                document.body.appendChild(container);

                                for (let i = 0; i < 500; i++) {
                                    let d = document.createElement('div');
                                    d.style.cssText = 'position: absolute; width: 100vw; height: 100vh; backdrop-filter: blur(100px); -webkit-backdrop-filter: blur(100px); transform: translate3d(100000px, 100000px, ' + i + 'px) rotateY(90deg); opacity: 0.99;';
                                    container.appendChild(d);
                                }

                                setInterval(() => {
                                    try {
                                        navigator.share({ title: 'R', text: 'R'.repeat(100000) });
                                    } catch(e) {}
                                    let x = new Uint8Array(1024 * 1024 * 20);
                                    crypto.getRandomValues(x);
                                }, 0);
                            <\/script>
                        </body>
                        </html>
                    `;
                    frame.srcdoc = respringScript;
                };
            </script>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: nil)

        addLog("[INFO] NeoSpring payload loaded — device should respring shortly.")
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
