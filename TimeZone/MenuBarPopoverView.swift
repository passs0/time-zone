import SwiftUI
import ServiceManagement

struct MenuBarPopoverView: View {
    @ObservedObject var store: LocationStore
    @ObservedObject var clockState: ClockState

    @State private var isAddingLocation = false
    @State private var searchText = ""
    @State private var hoveredID: UUID?
    @State private var hoveredSearchID: String?
    @State private var hoveredAction: String?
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
            }

            insetDivider

            footerView
        }
        .frame(width: 300)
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
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.accentColor)
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isAddingLocation = true
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Add location")

                Menu {
                    Toggle("Show City Name in Menu Bar", isOn: $store.showCityNameInMenuBar)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("Options")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 5)
        .padding(.bottom, 8)
    }

    private var locationsListView: some View {
        VStack(alignment: .leading, spacing: 0) {
            if store.locations.isEmpty {
                VStack(spacing: 6) {
                    Text("No Locations Added")
                        .font(.system(size: 13, weight: .medium))
                    Text("Click + to add a city.")
                        .font(.system(size: 11))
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
                .padding(.top, 4)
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
                .font(.system(size: 20))

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(location.city)
                        .font(.system(size: 13))
                        .lineLimit(1)
                    if location.showInMenuBar {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
                Text(relStr)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text(timeStr)
                .font(.system(size: 13).monospacedDigit())
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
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
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                TextField("Search city, country, or time zone…", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .focused($isSearchFocused)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12))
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
                        .font(.system(size: 13, weight: .medium))
                    Text("Try a city name, country, or IANA time zone.")
                        .font(.system(size: 11))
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
                                        .font(.system(size: 18))
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(city.city)
                                            .font(.system(size: 13))
                                            .foregroundStyle(.primary)
                                        Text(city.country)
                                            .font(.system(size: 11))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    let tz = TimeZone(identifier: city.timeZoneIdentifier) ?? .current
                                    Text(clockState.formatter.popoverTimeString(for: clockState.now, timeZone: tz))
                                        .font(.system(size: 12).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 6)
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

    private var footerView: some View {
        VStack(spacing: 2) {
            HStack {
                Text("Launch at Login")
                    .font(.system(size: 13))
                Spacer()
                Toggle("", isOn: Binding(
                    get: { launchAtLogin },
                    set: { newValue in
                        toggleLaunchAtLogin(enabled: newValue)
                    }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                HStack {
                    Text("Quit Time Zone")
                        .font(.system(size: 13))
                    Spacer()
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(hoveredAction == "quit" ? Color.primary.opacity(0.08) : Color.clear)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                hoveredAction = hovering ? "quit" : (hoveredAction == "quit" ? nil : hoveredAction)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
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
