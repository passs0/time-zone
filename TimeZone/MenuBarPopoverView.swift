import AppKit
import ServiceManagement
import SwiftUI

struct MenuBarPopoverView: View {
    @ObservedObject var store: LocationStore
    @ObservedObject var clockState: ClockState

    @State private var isAddingLocation = false
    @State private var searchText = ""
    @State private var hoveredID: UUID?
    @State private var hoveredSearchID: String?
    @State private var measuredRowHeight: CGFloat = 41
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerView

            insetDivider

            if isAddingLocation {
                addLocationView
            } else {
                locationsListView

                insetDivider

                optionsSection

                insetDivider

                footerView
            }
        }
        .frame(width: 300)
        .background(FlushMenuBarPositioner())
        .onAppear {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }

    private var insetDivider: some View {
        Divider()
            .padding(.horizontal, 14)
    }

    private var headerView: some View {
        HStack(spacing: 8) {
            Text(isAddingLocation ? "Add Location" : "Time Zone")
                .font(.body.weight(.semibold))

            Spacer()

            if isAddingLocation {
                Button("Done") {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isAddingLocation = false
                        searchText = ""
                    }
                }
                .buttonStyle(.plain)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.accentColor)
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isAddingLocation = true
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Add location")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    private var locationsListView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if store.locations.isEmpty {
                VStack(spacing: 4) {
                    Text("No Locations Added")
                        .font(.body.weight(.medium))
                    Text("Click + to add a city.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .padding(.horizontal, 14)
            } else {
                let rowStep = measuredRowHeight + 2
                let totalHeight = CGFloat(store.locations.count) * rowStep + 2
                let listHeight = min(totalHeight, 320)

                List {
                    ForEach(store.locations) { location in
                        locationRow(location)
                            .onGeometryChange(for: CGFloat.self) { proxy in
                                proxy.size.height
                            } action: { newHeight in
                                if newHeight > 0, abs(measuredRowHeight - newHeight) > 0.5 {
                                    measuredRowHeight = newHeight
                                }
                            }
                            .listRowInsets(EdgeInsets(top: 1, leading: 0, bottom: 1, trailing: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    store.toggleMenuBar(for: location.id)
                                } label: {
                                    Image(systemName: location.showInMenuBar ? "pin.slash" : "pin")
                                }
                                .accessibilityLabel(location.showInMenuBar ? "Unpin from Menu Bar" : "Pin to Menu Bar")
                                .tint(location.showInMenuBar ? .gray : .accentColor)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    store.remove(id: location.id)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .accessibilityLabel("Delete")
                            }
                            .contextMenu {
                                Button {
                                    store.toggleMenuBar(for: location.id)
                                } label: {
                                    Label(
                                        location.showInMenuBar ? "Unpin from Menu Bar" : "Pin to Menu Bar",
                                        systemImage: location.showInMenuBar ? "pin.slash" : "pin"
                                    )
                                }
                                Divider()
                                Button(role: .destructive) {
                                    store.remove(id: location.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDisabled(totalHeight <= 320)
                .frame(height: listHeight)
                .padding(.horizontal, 6)
                .padding(.vertical, 5)
            }
        }
    }

    private func locationRow(_ location: SavedLocation) -> some View {
        let isHovered = hoveredID == location.id
        let tz = location.timeZone
        let timeStr = clockState.formatter.popoverTimeString(for: clockState.now, timeZone: tz)
        let relStr = clockState.formatter.relativeDayAndOffset(for: clockState.now, timeZone: tz)

        return HStack(spacing: 10) {
            Text(location.flag)
                .font(.title3)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(location.city)
                        .font(.body.weight(.medium))
                        .lineLimit(1)
                    if location.showInMenuBar {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Text(relStr)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(timeStr)
                .font(.body.monospacedDigit())
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isHovered ? Color.primary.opacity(0.08) : Color.clear)
        )
        .contentShape(Rectangle())
        .onHover { hovering in
            hoveredID = hovering ? location.id : (hoveredID == location.id ? nil : hoveredID)
        }
        .onTapGesture {
            store.toggleMenuBar(for: location.id)
        }
    }

    private var addLocationView: some View {
        let results = LocationDatabase.search(searchText)

        return VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("Search city, country, or time zone…", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.body)
                    .focused($isSearchFocused)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .onAppear {
                isSearchFocused = true
            }

            if results.isEmpty {
                VStack(spacing: 4) {
                    Text("No Matching Locations")
                        .font(.body.weight(.medium))
                    Text("Try a city name, country, or IANA time zone.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 120)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(results.prefix(60)) { city in
                            Button {
                                store.add(city, pinToMenuBar: true)
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    isAddingLocation = false
                                    searchText = ""
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    Text(city.flag)
                                        .font(.title3)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(city.city)
                                            .font(.body)
                                            .foregroundStyle(.primary)
                                        Text(city.country)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    let tz = TimeZone(identifier: city.timeZoneIdentifier) ?? .current
                                    Text(clockState.formatter.popoverTimeString(for: clockState.now, timeZone: tz))
                                        .font(.subheadline.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(hoveredSearchID == city.id ? Color.primary.opacity(0.08) : Color.clear)
                                )
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .onHover { hovering in
                                hoveredSearchID = hovering ? city.id : (hoveredSearchID == city.id ? nil : hoveredSearchID)
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 6)
                }
                .frame(height: 260)
            }
        }
    }

    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            ToggleRow(
                title: "Show City Name",
                isOn: $store.showCityNameInMenuBar
            )

            ToggleRow(
                title: "Launch at Login",
                isOn: Binding(
                    get: { launchAtLogin },
                    set: { newValue in
                        toggleLaunchAtLogin(enabled: newValue)
                    }
                )
            )
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
    }

    private var footerView: some View {
        VStack(alignment: .leading, spacing: 2) {
            HoverMenuRow {
                UpdateChecker.check(repo: "passs0/time-zone", appName: "Time Zone")
            } label: {
                Text("Check for Updates…")
                    .font(.body)
            }

            Divider()
                .padding(.horizontal, 8)
                .padding(.vertical, 4)

            HoverMenuRow {
                NSApplication.shared.terminate(nil)
            } label: {
                Text("Quit Time Zone")
                    .font(.body)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
    }

    private func toggleLaunchAtLogin(enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            launchAtLogin = SMAppService.mainApp.status == .enabled
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}

private struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundStyle(.primary)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(.accentColor)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }
}

private struct HoverMenuRow<Label: View>: View {
    let action: () -> Void
    @ViewBuilder let label: () -> Label
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            label()
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isHovered ? Color.primary.opacity(0.08) : Color.clear)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

private struct FlushMenuBarPositioner: NSViewRepresentable {
    func makeNSView(context: Context) -> AnchorView { AnchorView() }
    func updateNSView(_ nsView: AnchorView, context: Context) {
        nsView.snapToMenuBar()
    }

    final class AnchorView: NSView {
        nonisolated(unsafe) private var observers: [NSObjectProtocol] = []
        private weak var observedWindow: NSWindow?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            guard observedWindow !== window else {
                snapToMenuBar()
                return
            }
            clearObservers()
            observedWindow = window
            guard let window else { return }

            let center = NotificationCenter.default
            let names: [Notification.Name] = [
                NSWindow.didBecomeKeyNotification,
                NSWindow.didChangeOcclusionStateNotification,
                NSWindow.didResizeNotification,
                NSWindow.didMoveNotification
            ]
            for name in names {
                let token = center.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                    MainActor.assumeIsolated {
                        self?.snapToMenuBar()
                    }
                }
                observers.append(token)
            }
            snapToMenuBar()
        }

        override func viewWillDraw() {
            super.viewWillDraw()
            snapToMenuBar()
        }

        func snapToMenuBar() {
            guard let window, let screen = window.screen ?? NSScreen.main else { return }
            let targetMaxY = screen.visibleFrame.maxY
            let delta = targetMaxY - window.frame.maxY
            if delta > 0.25 && delta <= 16 {
                window.setFrameOrigin(NSPoint(x: window.frame.origin.x, y: targetMaxY - window.frame.height))
            }
        }

        private func clearObservers() {
            let center = NotificationCenter.default
            for token in observers {
                center.removeObserver(token)
            }
            observers.removeAll()
        }

        deinit {
            let center = NotificationCenter.default
            for token in observers {
                center.removeObserver(token)
            }
        }
    }
}
