import Foundation

/// Reads macOS native menu bar clock preferences (`com.apple.menuextra.clock` and global locale)
/// and formats dates/times for any target `TimeZone` to match the native system clock.
final class NativeClockFormatter {
    struct ClockPreferences: Equatable {
        let showDayOfWeek: Bool
        let showDate: Int // 0 = when space allows / compact, 1 = always, 2 = never
        let show24Hour: Bool
        let showAMPM: Bool
        let showSeconds: Bool
        let localeIdentifier: String

        static func current() -> ClockPreferences {
            let clockDefaults = UserDefaults(suiteName: "com.apple.menuextra.clock")
            let globalDefaults = UserDefaults.standard

            let showDayOfWeek: Bool
            if clockDefaults?.object(forKey: "ShowDayOfWeek") != nil {
                showDayOfWeek = clockDefaults?.bool(forKey: "ShowDayOfWeek") ?? true
            } else {
                showDayOfWeek = true
            }

            let showDate = clockDefaults?.object(forKey: "ShowDate") != nil
                ? (clockDefaults?.integer(forKey: "ShowDate") ?? 0)
                : 0

            let showAMPM: Bool
            if clockDefaults?.object(forKey: "ShowAMPM") != nil {
                showAMPM = clockDefaults?.bool(forKey: "ShowAMPM") ?? true
            } else {
                showAMPM = true
            }

            let showSeconds = clockDefaults?.bool(forKey: "ShowSeconds") ?? false

            let locale = Locale.autoupdatingCurrent
            let show24Hour: Bool
            if clockDefaults?.object(forKey: "Show24Hour") != nil {
                show24Hour = clockDefaults?.bool(forKey: "Show24Hour") ?? false
            } else if globalDefaults.object(forKey: "AppleICUForce24HourTime") != nil {
                show24Hour = globalDefaults.bool(forKey: "AppleICUForce24HourTime")
            } else {
                let template = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? ""
                show24Hour = template.contains("H") || template.contains("k")
            }

            return ClockPreferences(
                showDayOfWeek: showDayOfWeek,
                showDate: showDate,
                show24Hour: show24Hour,
                showAMPM: showAMPM,
                showSeconds: showSeconds,
                localeIdentifier: locale.identifier
            )
        }
    }

    private var cachedPreferences: ClockPreferences
    private var menuBarFormatter: DateFormatter
    private var popoverTimeFormatter: DateFormatter
    private var popoverDateFormatter: DateFormatter

    init() {
        let prefs = ClockPreferences.current()
        self.cachedPreferences = prefs
        self.menuBarFormatter = Self.buildMenuBarFormatter(for: prefs)
        self.popoverTimeFormatter = Self.buildPopoverTimeFormatter(for: prefs)
        self.popoverDateFormatter = Self.buildPopoverDateFormatter(for: prefs)
    }

    /// Refreshes cached formatters if system clock preferences or locale changed.
    func refreshIfNeeded() {
        let latest = ClockPreferences.current()
        guard latest != cachedPreferences else { return }
        cachedPreferences = latest
        menuBarFormatter = Self.buildMenuBarFormatter(for: latest)
        popoverTimeFormatter = Self.buildPopoverTimeFormatter(for: latest)
        popoverDateFormatter = Self.buildPopoverDateFormatter(for: latest)
    }

    var includesSeconds: Bool {
        cachedPreferences.showSeconds
    }

    func menuBarString(for date: Date, timeZone: TimeZone) -> String {
        menuBarFormatter.timeZone = timeZone
        return menuBarFormatter.string(from: date)
    }

    func popoverTimeString(for date: Date, timeZone: TimeZone) -> String {
        popoverTimeFormatter.timeZone = timeZone
        return popoverTimeFormatter.string(from: date)
    }

    func popoverDateString(for date: Date, timeZone: TimeZone) -> String {
        popoverDateFormatter.timeZone = timeZone
        return popoverDateFormatter.string(from: date)
    }

    /// Returns a human-readable relative day and offset label, e.g. "Today · +3h" or "Tomorrow · +13h30m".
    func relativeDayAndOffset(for date: Date, timeZone: TimeZone) -> String {
        let localTZ = TimeZone.autoupdatingCurrent
        var localCal = Calendar.autoupdatingCurrent
        localCal.timeZone = localTZ

        var targetCal = Calendar.autoupdatingCurrent
        targetCal.timeZone = timeZone

        let localComponents = localCal.dateComponents([.year, .month, .day], from: date)
        let targetComponents = targetCal.dateComponents([.year, .month, .day], from: date)
        let localDay = localCal.date(from: localComponents) ?? date
        let targetDay = localCal.date(from: targetComponents) ?? date
        let dayDiff = localCal.dateComponents([.day], from: localDay, to: targetDay).day ?? 0

        let dayLabel: String
        switch dayDiff {
        case 0: dayLabel = "Today"
        case 1: dayLabel = "Tomorrow"
        case -1: dayLabel = "Yesterday"
        default:
            dayLabel = popoverDateString(for: date, timeZone: timeZone)
        }

        let secDiff = timeZone.secondsFromGMT(for: date) - localTZ.secondsFromGMT(for: date)
        if secDiff == 0 {
            return "\(dayLabel) · Same time"
        }

        let sign = secDiff > 0 ? "+" : "-"
        let absMinutes = abs(secDiff) / 60
        let hours = absMinutes / 60
        let mins = absMinutes % 60
        let offsetLabel = mins == 0 ? "\(sign)\(hours)h" : "\(sign)\(hours)h \(mins)m"
        return "\(dayLabel) · \(offsetLabel)"
    }

    private static func buildMenuBarFormatter(for prefs: ClockPreferences) -> DateFormatter {
        let formatter = DateFormatter()
        let locale = Locale(identifier: prefs.localeIdentifier)
        formatter.locale = locale

        var dateParts: [String] = []
        if prefs.showDayOfWeek {
            dateParts.append("EEE")
        }
        if prefs.showDate != 2 {
            let dateTemplate = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale) ?? "MMM d"
            dateParts.append(dateTemplate.replacingOccurrences(of: ",", with: ""))
        }

        let timeFormat = buildTimeFormatString(for: prefs, locale: locale)
        let allParts = dateParts + [timeFormat]
        formatter.dateFormat = allParts.joined(separator: " ")
        return formatter
    }

    private static func buildPopoverTimeFormatter(for prefs: ClockPreferences) -> DateFormatter {
        let formatter = DateFormatter()
        let locale = Locale(identifier: prefs.localeIdentifier)
        formatter.locale = locale
        formatter.dateFormat = buildTimeFormatString(for: prefs, locale: locale)
        return formatter
    }

    private static func buildTimeFormatString(for prefs: ClockPreferences, locale: Locale) -> String {
        var template = prefs.show24Hour ? "HHmm" : "hmm"
        if prefs.showSeconds {
            template += "ss"
        }

        var format = DateFormatter.dateFormat(fromTemplate: template, options: 0, locale: locale) ?? "h:mm a"
        if prefs.show24Hour || !prefs.showAMPM {
            format = format
                .replacingOccurrences(of: " a", with: "")
                .replacingOccurrences(of: "a ", with: "")
                .replacingOccurrences(of: "a", with: "")
        }
        return format.trimmingCharacters(in: .whitespaces)
    }

    private static func buildPopoverDateFormatter(for prefs: ClockPreferences) -> DateFormatter {
        let formatter = DateFormatter()
        let locale = Locale(identifier: prefs.localeIdentifier)
        formatter.locale = locale
        formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "EEEMMMd", options: 0, locale: locale) ?? "EEE, MMM d"
        return formatter
    }
}
