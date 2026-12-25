import AppKit
import SwiftUI

final class ClockState: ObservableObject {
    @Published var now = Date()
    let formatter = NativeClockFormatter()
    private var tickTimer: Timer?

    init() {
        setupObservers()
        scheduleNextTick()
    }

    deinit {
        tickTimer?.invalidate()
    }

    private func setupObservers() {
        let center = NotificationCenter.default
        center.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: nil, queue: .main) { notification in
            guard let window = notification.object as? NSWindow,
                  window.isVisible,
                  window.frame.height > 60,
                  let screen = window.screen ?? NSScreen.main else { return }
            let targetMaxY = screen.visibleFrame.maxY - 1
            if abs(window.frame.maxY - targetMaxY) > 0.5, window.frame.maxY <= screen.visibleFrame.maxY {
                window.setFrameOrigin(NSPoint(x: window.frame.origin.x, y: targetMaxY - window.frame.height))
            }
        }
        center.addObserver(forName: .NSSystemClockDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.handleSystemChange()
        }
        center.addObserver(forName: NSLocale.currentLocaleDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.handleSystemChange()
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.handleSystemChange()
        }

        let distCenter = DistributedNotificationCenter.default()
        for name in [
            "com.apple.menuextra.clock",
            "AppleDatePreferencesChangedNotification",
            "AppleTimePreferencesChangedNotification"
        ] {
            distCenter.addObserver(forName: Notification.Name(name), object: nil, queue: .main) { [weak self] _ in
                self?.handleSystemChange()
            }
        }
    }

    private func handleSystemChange() {
        formatter.refreshIfNeeded()
        now = Date()
        scheduleNextTick()
    }

    private func scheduleNextTick() {
        tickTimer?.invalidate()

        let current = Date()
        let interval: TimeInterval = formatter.includesSeconds ? 1.0 : 60.0
        let secondsSinceEpoch = current.timeIntervalSince1970
        let nextBoundary = (floor(secondsSinceEpoch / interval) + 1.0) * interval
        let delay = max(0.05, nextBoundary - secondsSinceEpoch)

        let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.formatter.refreshIfNeeded()
            self.now = Date()
            self.scheduleNextTick()
        }
        RunLoop.main.add(timer, forMode: .common)
        tickTimer = timer
    }
}

@main
struct TimeZoneApp: App {
    @StateObject private var locationStore = LocationStore()
    @StateObject private var clockState = ClockState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarPopoverView(store: locationStore, clockState: clockState)
        } label: {
            MenuBarLabelView(store: locationStore, clockState: clockState)
        }
        .menuBarExtraStyle(.window)
    }
}

private struct MenuBarLabelView: View {
    @ObservedObject var store: LocationStore
    @ObservedObject var clockState: ClockState

    var body: some View {
        let pinned = store.menuBarLocations
        if pinned.isEmpty {
            Image(systemName: "globe")
        } else {
            let text = pinned.map { loc in
                let timeStr = clockState.formatter.menuBarString(for: clockState.now, timeZone: loc.timeZone)
                return store.showCityNameInMenuBar ? "\(loc.flag) \(loc.city) \(timeStr)" : "\(loc.flag) \(timeStr)"
            }.joined(separator: "  ·  ")

            Text(text)
                .monospacedDigit()
        }
    }
}
