import SwiftUI
import AppKit
import Charts

private enum Palette {
    static let bg = Color(red: 0.035, green: 0.045, blue: 0.09)
    static let panel = Color.white.opacity(0.065)
    static let line = Color.white.opacity(0.10)
    static let cyan = Color(red: 0.27, green: 0.88, blue: 1.0)
    static let violet = Color(red: 0.62, green: 0.48, blue: 1.0)
    static let mint = Color(red: 0.35, green: 0.95, blue: 0.72)
}

struct DashboardView: View {
    @StateObject private var model = OrbitModel()
    @State private var selectedTab = "Overview"
    @State private var note = UserDefaults.standard.string(forKey: "orbit.note") ?? ""
    @State private var showLauncher = false
    @State private var search = ""
    @State private var pulse = false

    private let tabs = ["Overview", "Launchpad", "Focus", "About"]

    var body: some View {
        ZStack {
            Palette.bg.ignoresSafeArea()
            ambientBackground
            VStack(spacing: 0) {
                header
                HStack(spacing: 8) {
                    ForEach(tabs, id: \.self) { tab in
                        Button { withAnimation(.spring(response: 0.35)) { selectedTab = tab } } label: {
                            HStack(spacing: 7) {
                                Image(systemName: icon(for: tab))
                                Text(tab)
                            }
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.52))
                            .padding(.horizontal, 14).padding(.vertical, 9)
                            .background(selectedTab == tab ? Color.white.opacity(0.12) : .clear, in: Capsule())
                        }.buttonStyle(.plain)
                    }
                    Spacer()
                    Text("LIVE LOCAL DASHBOARD")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.5).foregroundStyle(Palette.mint.opacity(0.8))
                }
                .padding(.horizontal, 30).padding(.vertical, 13)
                Rectangle().fill(Palette.line).frame(height: 1)
                ScrollView {
                    Group {
                        switch selectedTab {
                        case "Launchpad": launchpad
                        case "Focus": focusPage
                        case "About": aboutPage
                        default: overview
                        }
                    }
                    .padding(30)
                }
            }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
        .sheet(isPresented: $showLauncher) { quickLauncher }
        .background(WindowConfigurator())
    }

    private var ambientBackground: some View {
        GeometryReader { geo in
            ZStack {
                Circle().fill(Palette.violet.opacity(0.16)).frame(width: 460).blur(radius: 100)
                    .position(x: geo.size.width * 0.84, y: 80)
                Circle().fill(Palette.cyan.opacity(0.10)).frame(width: 390).blur(radius: 100)
                    .position(x: 80, y: geo.size.height * 0.86)
                RadialGradient(colors: [.white.opacity(0.035), .clear], center: .center, startRadius: 2, endRadius: 520)
            }.ignoresSafeArea()
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().stroke(Palette.cyan.opacity(0.35), lineWidth: 1).frame(width: 38, height: 38)
                Circle().fill(Palette.cyan.opacity(0.12)).frame(width: 29, height: 29)
                Image(systemName: "sparkle").font(.system(size: 16, weight: .bold)).foregroundStyle(Palette.cyan)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("ORBIT").font(.system(size: 18, weight: .black, design: .rounded)).tracking(3)
                Text("YOUR MAC. ONE BEAUTIFUL COMMAND CENTER.").font(.system(size: 8, weight: .bold)).tracking(1.4).foregroundStyle(.white.opacity(0.42))
            }
            Spacer()
            Button { showLauncher = true } label: {
                Label("Quick launch", systemImage: "command")
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(.white.opacity(0.09), in: Capsule())
                    .overlay(Capsule().stroke(Palette.line, lineWidth: 1))
            }.buttonStyle(.plain)
            Circle().fill(Palette.mint).frame(width: 7, height: 7)
            Text("SYSTEM ONLINE").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(.white.opacity(0.65))
        }
        .padding(.horizontal, 30).padding(.top, 23).padding(.bottom, 18)
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(greeting).font(.system(size: 31, weight: .bold, design: .rounded))
                    Text(Date.now.formatted(date: .complete, time: .shortened)).font(.system(size: 12)).foregroundStyle(.white.opacity(0.48))
                }
                Spacer()
                Text("⌘ K").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(.white.opacity(0.55))
                    .padding(10).background(Palette.panel, in: RoundedRectangle(cornerRadius: 10))
            }
            HStack(spacing: 14) {
                metricCard(title: "UPTIME", value: model.uptime, detail: "Since last boot", icon: "clock", tint: Palette.cyan)
                metricCard(title: "MEMORY", value: model.memory, detail: "Physical memory", icon: "memorychip", tint: Palette.violet)
                metricCard(title: "PROCESSOR", value: "Apple silicon", detail: "Native architecture", icon: "cpu", tint: Palette.mint)
            }
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 15) {
                    sectionHeading("THE ORBIT", subtitle: "Your favourite tools, one click away")
                    HStack(spacing: 12) {
                        launchTile("Safari", icon: "safari", color: Palette.cyan, bundle: "com.apple.Safari")
                        launchTile("Music", icon: "music.note", color: Palette.violet, bundle: "com.apple.Music")
                        launchTile("Terminal", icon: "terminal", color: Palette.mint, bundle: "com.apple.Terminal")
                        launchTile("Xcode", icon: "hammer", color: .orange, bundle: "com.apple.dt.Xcode")
                    }
                    sectionHeading("SYSTEM PULSE", subtitle: "A live view of your Mac")
                    HStack(spacing: 10) {
                        pulseRow("macOS", value: ProcessInfo.processInfo.operatingSystemVersionString, icon: "desktopcomputer")
                        pulseRow("Architecture", value: "Apple silicon", icon: "cpu")
                    }
                    HStack(spacing: 10) {
                        pulseRow("Physical memory", value: ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory), icon: "memorychip")
                        pulseRow("App version", value: "1.0 · Native SwiftUI", icon: "sparkles")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 13) {
                    sectionHeading("QUICK NOTE", subtitle: "Saved privately on this Mac")
                    TextEditor(text: $note)
                        .font(.system(size: 12)).scrollContentBackground(.hidden)
                        .foregroundStyle(.white.opacity(0.88))
                        .padding(9).frame(minHeight: 150)
                        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 13))
                        .overlay(RoundedRectangle(cornerRadius: 13).stroke(Palette.line, lineWidth: 1))
                        .onChange(of: note) { _, value in UserDefaults.standard.set(value, forKey: "orbit.note") }
                    HStack {
                        Label("Auto-saved", systemImage: "checkmark.circle.fill").foregroundStyle(Palette.mint)
                        Spacer()
                        Button("Clear") { note = "" }.foregroundStyle(.white.opacity(0.6))
                    }.font(.system(size: 10, weight: .medium)).buttonStyle(.plain)
                    Spacer(minLength: 0)
                    HStack(spacing: 8) {
                        Image(systemName: "lock.shield").foregroundStyle(Palette.cyan)
                        Text("Your note stays on this Mac.").foregroundStyle(.white.opacity(0.55))
                    }.font(.system(size: 10))
                }
                .padding(17).frame(width: 270, alignment: .leading)
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Palette.line, lineWidth: 1))
            }
            HStack {
                Label("Designed for macOS", systemImage: "apple.logo")
                Spacer()
                Text("ORBIT  /  MADE TO FEEL LIKE THE FUTURE").tracking(1.1)
            }.font(.system(size: 9, weight: .semibold)).foregroundStyle(.white.opacity(0.34))
        }
    }

    private var launchpad: some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionHeading("LAUNCHPAD", subtitle: "Your Mac essentials, arranged in orbit.")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 4), spacing: 14) {
                launchTile("Safari", icon: "safari", color: Palette.cyan, bundle: "com.apple.Safari")
                launchTile("Music", icon: "music.note", color: Palette.violet, bundle: "com.apple.Music")
                launchTile("Terminal", icon: "terminal", color: Palette.mint, bundle: "com.apple.Terminal")
                launchTile("Xcode", icon: "hammer", color: .orange, bundle: "com.apple.dt.Xcode")
                launchTile("Finder", icon: "folder", color: .blue, bundle: "com.apple.finder")
                launchTile("System Settings", icon: "gearshape", color: .gray, bundle: "com.apple.systempreferences")
                launchTile("Activity Monitor", icon: "waveform.path.ecg", color: .pink, bundle: "com.apple.ActivityMonitor")
                launchTile("Calculator", icon: "calculator", color: .green, bundle: "com.apple калькулятор")
            }
            Text("Tip: add your own favourite apps by editing the app list in DashboardView.swift.")
                .font(.system(size: 11)).foregroundStyle(.white.opacity(0.45))
        }
    }

    private var focusPage: some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionHeading("FOCUS MODE", subtitle: "A quiet space to get one thing done.")
            VStack(spacing: 18) {
                ZStack {
                    Circle().stroke(.white.opacity(0.08), lineWidth: 13).frame(width: 210, height: 210)
                    Circle().trim(from: 0, to: model.focusProgress).stroke(AngularGradient(colors: [Palette.cyan, Palette.violet, Palette.cyan], center: .center), style: StrokeStyle(lineWidth: 13, lineCap: .round)).rotationEffect(.degrees(-90)).frame(width: 210, height: 210)
                    VStack(spacing: 5) {
                        Text(model.focusTime).font(.system(size: 43, weight: .light, design: .rounded).monospacedDigit())
                        Text(model.isFocusing ? "STAY IN THE ZONE" : "READY WHEN YOU ARE").font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(.white.opacity(0.48))
                    }
                }.padding(.vertical, 12)
                HStack(spacing: 10) {
                    Button { model.toggleFocus() } label: { Label(model.isFocusing ? "Pause" : "Start focus", systemImage: model.isFocusing ? "pause.fill" : "play.fill") }.buttonStyle(OrbitButtonStyle())
                    Button { model.resetFocus() } label: { Label("Reset", systemImage: "arrow.counterclockwise") }.buttonStyle(OrbitSecondaryButtonStyle())
                }
                Text("25-minute focus session · 5-minute break is a great starting rhythm.")
                    .font(.system(size: 11)).foregroundStyle(.white.opacity(0.45))
            }
            .frame(maxWidth: .infinity).padding(30)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Palette.line, lineWidth: 1))
        }
    }

    private var aboutPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeading("BUILT DIFFERENT", subtitle: "Orbit is a small, local-first command center.")
            Text("Orbit brings your favourite apps, a private scratchpad and a focus timer into one polished native macOS window. It uses SwiftUI and Apple's built-in frameworks — no account, no analytics and no network connection required.")
                .font(.system(size: 14)).lineSpacing(6).foregroundStyle(.white.opacity(0.72)).frame(maxWidth: 680, alignment: .leading)
            HStack(spacing: 12) {
                featurePill("Native SwiftUI", icon: "swift")
                featurePill("Local-first", icon: "lock.fill")
                featurePill("No subscriptions", icon: "heart.fill")
            }
        }
    }

    private var quickLauncher: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("QUICK LAUNCH").font(.system(size: 13, weight: .black)).tracking(2)
            TextField("Search your Mac apps…", text: $search).textFieldStyle(.roundedBorder)
            ForEach(filteredApps, id: \.bundle) { app in
                Button { NSWorkspace.shared.launchApplication(withBundleIdentifier: app.bundle, options: [], additionalEventParamDescriptor: nil, launchIdentifier: nil); showLauncher = false } label: {
                    Label(app.name, systemImage: app.icon).frame(maxWidth: .infinity, alignment: .leading).padding(9)
                }.buttonStyle(.plain)
            }
            Spacer()
        }.padding(22).frame(width: 340, height: 360).background(Palette.bg)
    }

    private var filteredApps: [OrbitApp] {
        let apps = [OrbitApp(name: "Safari", icon: "safari", bundle: "com.apple.Safari"), OrbitApp(name: "Music", icon: "music.note", bundle: "com.apple.Music"), OrbitApp(name: "Terminal", icon: "terminal", bundle: "com.apple.Terminal"), OrbitApp(name: "Xcode", icon: "hammer", bundle: "com.apple.dt.Xcode"), OrbitApp(name: "Finder", icon: "folder", bundle: "com.apple.finder"), OrbitApp(name: "System Settings", icon: "gearshape", bundle: "com.apple.systempreferences"), OrbitApp(name: "Activity Monitor", icon: "waveform.path.ecg", bundle: "com.apple.ActivityMonitor")]
        return apps.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        return hour < 12 ? "Good morning." : (hour < 17 ? "Good afternoon." : "Good evening.")
    }

    private func icon(for tab: String) -> String {
        switch tab { case "Launchpad": "square.grid.2x2"; case "Focus": "timer"; case "About": "sparkles"; default: "square.grid.2x2.fill" }
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 11, weight: .black)).tracking(1.7).foregroundStyle(.white.opacity(0.88))
            Text(subtitle).font(.system(size: 10)).foregroundStyle(.white.opacity(0.42))
        }
    }

    private func metricCard(title: String, value: String, detail: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack { Image(systemName: icon).foregroundStyle(tint); Spacer(); Circle().fill(tint).frame(width: 5, height: 5) }
            Text(value).font(.system(size: 23, weight: .semibold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 9, weight: .black)).tracking(1.3).foregroundStyle(.white.opacity(0.55))
                Text(detail).font(.system(size: 9)).foregroundStyle(.white.opacity(0.35))
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading).frame(height: 126)
        .background(Palette.panel, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(Palette.line, lineWidth: 1))
    }

    private func launchTile(_ name: String, icon: String, color: Color, bundle: String) -> some View {
        Button { NSWorkspace.shared.launchApplication(withBundleIdentifier: bundle, options: [], additionalEventParamDescriptor: nil, launchIdentifier: nil) } label: {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon).font(.system(size: 22, weight: .medium)).foregroundStyle(color)
                    .frame(width: 43, height: 43).background(color.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))
                Text(name).font(.system(size: 11, weight: .semibold)).foregroundStyle(.white.opacity(0.88))
                Text("OPEN APP  ↗").font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(.white.opacity(0.35))
            }.frame(maxWidth: .infinity, minHeight: 112, alignment: .leading).padding(14)
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(Palette.line, lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func pulseRow(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(Palette.cyan).frame(width: 28, height: 28).background(Palette.cyan.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 9, weight: .semibold)).foregroundStyle(.white.opacity(0.48))
                Text(value).font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.88)).lineLimit(1)
            }
            Spacer(minLength: 0)
        }.padding(11).frame(maxWidth: .infinity, alignment: .leading).background(Palette.panel, in: RoundedRectangle(cornerRadius: 13))
    }

    private func featurePill(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon).font(.system(size: 11, weight: .semibold)).padding(12).background(Palette.panel, in: Capsule())
    }
}

private struct OrbitApp { let name: String; let icon: String; let bundle: String }

@MainActor
final class OrbitModel: ObservableObject {
    @Published var uptime = "—"
    @Published var memory = "—"
    @Published var isFocusing = false
    @Published var focusSeconds = 25 * 60
    @Published var focusProgress = 1.0
    private var timer: Timer?
    private var focusTimer: Timer?

    var focusTime: String { String(format: "%02d:%02d", focusSeconds / 60, focusSeconds % 60) }

    func start() {
        refresh()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in Task { @MainActor in self?.refresh() } }
    }
    func stop() { timer?.invalidate(); focusTimer?.invalidate() }
    private func refresh() {
        let seconds = Int(ProcessInfo.processInfo.systemUptime)
        let days = seconds / 86400, hours = (seconds % 86400) / 3600, minutes = (seconds % 3600) / 60
        uptime = days > 0 ? "\(days)d \(hours)h" : "\(hours)h \(minutes)m"
        memory = ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .memory)
    }
    func toggleFocus() {
        isFocusing.toggle()
        focusTimer?.invalidate()
        guard isFocusing else { return }
        focusTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.focusSeconds > 0 { self.focusSeconds -= 1; self.focusProgress = Double(self.focusSeconds) / 1500 }
                else { self.isFocusing = false; self.focusTimer?.invalidate(); NSSound.beep() }
            }
        }
    }
    func resetFocus() { isFocusing = false; focusTimer?.invalidate(); focusSeconds = 25 * 60; focusProgress = 1 }
}

private struct OrbitButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.bg)
            .padding(.horizontal, 19).padding(.vertical, 12).background(Palette.cyan, in: Capsule()).scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}
private struct OrbitSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
            .padding(.horizontal, 19).padding(.vertical, 12).background(.white.opacity(0.10), in: Capsule()).scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

private struct WindowConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.title = "Orbit"
            window.titlebarAppearsTransparent = true
            window.backgroundColor = NSColor(red: 0.035, green: 0.045, blue: 0.09, alpha: 1)
            window.isMovableByWindowBackground = true
            window.center()
        }
        return view
    }
    func updateNSView(_ nsView: NSView, context: Context) { }
}
