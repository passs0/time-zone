import Foundation
import Combine

struct SavedLocation: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var city: String
    var country: String
    var countryCode: String
    var timeZoneIdentifier: String
    var showInMenuBar: Bool

    var flag: String {
        LocationDatabase.flagEmoji(for: countryCode)
    }

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }
}

struct WorldCity: Identifiable, Hashable {
    let id: String
    let city: String
    let country: String
    let countryCode: String
    let timeZoneIdentifier: String

    var flag: String {
        LocationDatabase.flagEmoji(for: countryCode)
    }
}

enum LocationDatabase {
    static func flagEmoji(for countryCode: String) -> String {
        let code = countryCode.uppercased()
        guard code.count == 2 else { return "🌐" }
        var scalars = String.UnicodeScalarView()
        for scalar in code.unicodeScalars {
            guard scalar.value >= 65, scalar.value <= 90,
                  let regional = UnicodeScalar(127397 + scalar.value) else {
                return "🌐"
            }
            scalars.append(regional)
        }
        return String(scalars)
    }

    static let curatedCities: [WorldCity] = [
        WorldCity(id: "us-nyc", city: "New York", country: "United States", countryCode: "US", timeZoneIdentifier: "America/New_York"),
        WorldCity(id: "us-sf", city: "San Francisco", country: "United States", countryCode: "US", timeZoneIdentifier: "America/Los_Angeles"),
        WorldCity(id: "us-la", city: "Los Angeles", country: "United States", countryCode: "US", timeZoneIdentifier: "America/Los_Angeles"),
        WorldCity(id: "us-chi", city: "Chicago", country: "United States", countryCode: "US", timeZoneIdentifier: "America/Chicago"),
        WorldCity(id: "us-den", city: "Denver", country: "United States", countryCode: "US", timeZoneIdentifier: "America/Denver"),
        WorldCity(id: "us-hnl", city: "Honolulu", country: "United States", countryCode: "US", timeZoneIdentifier: "Pacific/Honolulu"),
        WorldCity(id: "ca-tor", city: "Toronto", country: "Canada", countryCode: "CA", timeZoneIdentifier: "America/Toronto"),
        WorldCity(id: "ca-van", city: "Vancouver", country: "Canada", countryCode: "CA", timeZoneIdentifier: "America/Vancouver"),
        WorldCity(id: "mx-mex", city: "Mexico City", country: "Mexico", countryCode: "MX", timeZoneIdentifier: "America/Mexico_City"),
        WorldCity(id: "br-gru", city: "São Paulo", country: "Brazil", countryCode: "BR", timeZoneIdentifier: "America/Sao_Paulo"),
        WorldCity(id: "ar-bue", city: "Buenos Aires", country: "Argentina", countryCode: "AR", timeZoneIdentifier: "America/Argentina/Buenos_Aires"),
        WorldCity(id: "gb-lon", city: "London", country: "United Kingdom", countryCode: "GB", timeZoneIdentifier: "Europe/London"),
        WorldCity(id: "ie-dub", city: "Dublin", country: "Ireland", countryCode: "IE", timeZoneIdentifier: "Europe/Dublin"),
        WorldCity(id: "fr-par", city: "Paris", country: "France", countryCode: "FR", timeZoneIdentifier: "Europe/Paris"),
        WorldCity(id: "de-ber", city: "Berlin", country: "Germany", countryCode: "DE", timeZoneIdentifier: "Europe/Berlin"),
        WorldCity(id: "nl-ams", city: "Amsterdam", country: "Netherlands", countryCode: "NL", timeZoneIdentifier: "Europe/Amsterdam"),
        WorldCity(id: "ch-zrh", city: "Zurich", country: "Switzerland", countryCode: "CH", timeZoneIdentifier: "Europe/Zurich"),
        WorldCity(id: "es-mad", city: "Madrid", country: "Spain", countryCode: "ES", timeZoneIdentifier: "Europe/Madrid"),
        WorldCity(id: "it-rom", city: "Rome", country: "Italy", countryCode: "IT", timeZoneIdentifier: "Europe/Rome"),
        WorldCity(id: "se-sto", city: "Stockholm", country: "Sweden", countryCode: "SE", timeZoneIdentifier: "Europe/Stockholm"),
        WorldCity(id: "pl-waw", city: "Warsaw", country: "Poland", countryCode: "PL", timeZoneIdentifier: "Europe/Warsaw"),
        WorldCity(id: "gr-ath", city: "Athens", country: "Greece", countryCode: "GR", timeZoneIdentifier: "Europe/Athens"),
        WorldCity(id: "tr-ist", city: "Istanbul", country: "Türkiye", countryCode: "TR", timeZoneIdentifier: "Europe/Istanbul"),
        WorldCity(id: "il-tlv", city: "Tel Aviv", country: "Israel", countryCode: "IL", timeZoneIdentifier: "Asia/Jerusalem"),
        WorldCity(id: "ae-dxb", city: "Dubai", country: "United Arab Emirates", countryCode: "AE", timeZoneIdentifier: "Asia/Dubai"),
        WorldCity(id: "sa-ruh", city: "Riyadh", country: "Saudi Arabia", countryCode: "SA", timeZoneIdentifier: "Asia/Riyadh"),
        WorldCity(id: "za-jnb", city: "Johannesburg", country: "South Africa", countryCode: "ZA", timeZoneIdentifier: "Africa/Johannesburg"),
        WorldCity(id: "eg-cai", city: "Cairo", country: "Egypt", countryCode: "EG", timeZoneIdentifier: "Africa/Cairo"),
        WorldCity(id: "in-bom", city: "Mumbai", country: "India", countryCode: "IN", timeZoneIdentifier: "Asia/Kolkata"),
        WorldCity(id: "in-blr", city: "Bengaluru", country: "India", countryCode: "IN", timeZoneIdentifier: "Asia/Kolkata"),
        WorldCity(id: "th-bkk", city: "Bangkok", country: "Thailand", countryCode: "TH", timeZoneIdentifier: "Asia/Bangkok"),
        WorldCity(id: "vn-sgn", city: "Ho Chi Minh City", country: "Vietnam", countryCode: "VN", timeZoneIdentifier: "Asia/Ho_Chi_Minh"),
        WorldCity(id: "id-jkt", city: "Jakarta", country: "Indonesia", countryCode: "ID", timeZoneIdentifier: "Asia/Jakarta"),
        WorldCity(id: "sg-sin", city: "Singapore", country: "Singapore", countryCode: "SG", timeZoneIdentifier: "Asia/Singapore"),
        WorldCity(id: "my-kul", city: "Kuala Lumpur", country: "Malaysia", countryCode: "MY", timeZoneIdentifier: "Asia/Kuala_Lumpur"),
        WorldCity(id: "ph-mnl", city: "Manila", country: "Philippines", countryCode: "PH", timeZoneIdentifier: "Asia/Manila"),
        WorldCity(id: "hk-hkg", city: "Hong Kong", country: "Hong Kong", countryCode: "HK", timeZoneIdentifier: "Asia/Hong_Kong"),
        WorldCity(id: "tw-tpe", city: "Taipei", country: "Taiwan", countryCode: "TW", timeZoneIdentifier: "Asia/Taipei"),
        WorldCity(id: "cn-sha", city: "Shanghai", country: "China", countryCode: "CN", timeZoneIdentifier: "Asia/Shanghai"),
        WorldCity(id: "cn-bjs", city: "Beijing", country: "China", countryCode: "CN", timeZoneIdentifier: "Asia/Shanghai"),
        WorldCity(id: "kr-sel", city: "Seoul", country: "South Korea", countryCode: "KR", timeZoneIdentifier: "Asia/Seoul"),
        WorldCity(id: "jp-tyo", city: "Tokyo", country: "Japan", countryCode: "JP", timeZoneIdentifier: "Asia/Tokyo"),
        WorldCity(id: "jp-osa", city: "Osaka", country: "Japan", countryCode: "JP", timeZoneIdentifier: "Asia/Tokyo"),
        WorldCity(id: "au-syd", city: "Sydney", country: "Australia", countryCode: "AU", timeZoneIdentifier: "Australia/Sydney"),
        WorldCity(id: "au-mel", city: "Melbourne", country: "Australia", countryCode: "AU", timeZoneIdentifier: "Australia/Melbourne"),
        WorldCity(id: "nz-akl", city: "Auckland", country: "New Zealand", countryCode: "NZ", timeZoneIdentifier: "Pacific/Auckland"),
        WorldCity(id: "utc", city: "UTC", country: "Coordinated Universal Time", countryCode: "", timeZoneIdentifier: "UTC")
    ]

    /// Maps additional IANA identifiers to ISO 3166-1 alpha-2 codes when not in `curatedCities`.
    private static let tzCountryOverrides: [String: String] = [
        "America/Anchorage": "US", "America/Phoenix": "US", "America/Detroit": "US",
        "America/Montreal": "CA", "America/Edmonton": "CA", "America/Halifax": "CA",
        "America/Bogota": "CO", "America/Lima": "PE", "America/Santiago": "CL",
        "Europe/Lisbon": "PT", "Europe/Brussels": "BE", "Europe/Vienna": "AT",
        "Europe/Prague": "CZ", "Europe/Budapest": "HU", "Europe/Bucharest": "RO",
        "Europe/Oslo": "NO", "Europe/Copenhagen": "DK", "Europe/Helsinki": "FI",
        "Europe/Kyiv": "UA", "Europe/Moscow": "RU",
        "Asia/Karachi": "PK", "Asia/Dhaka": "BD", "Asia/Colombo": "LK",
        "Asia/Kathmandu": "NP", "Asia/Tehran": "IR", "Asia/Baghdad": "IQ",
        "Asia/Doha": "QA", "Asia/Kuwait": "KW", "Asia/Muscat": "OM",
        "Africa/Nairobi": "KE", "Africa/Lagos": "NG", "Africa/Casablanca": "MA",
        "Australia/Perth": "AU", "Australia/Brisbane": "AU", "Australia/Adelaide": "AU",
        "Pacific/Fiji": "FJ"
    ]

    static let allCities: [WorldCity] = {
        var result = curatedCities
        let curatedTZs = Set(curatedCities.map(\.timeZoneIdentifier))

        for identifier in TimeZone.knownTimeZoneIdentifiers.sorted() where !curatedTZs.contains(identifier) {
            let parts = identifier.split(separator: "/")
            guard parts.count >= 2 else { continue }
            let rawCity = parts.last.map { String($0).replacingOccurrences(of: "_", with: " ") } ?? identifier
            let countryCode = tzCountryOverrides[identifier] ?? ""
            let countryName = countryCode.isEmpty
                ? String(parts.first ?? "")
                : (Locale.current.localizedString(forRegionCode: countryCode) ?? countryCode)

            result.append(
                WorldCity(
                    id: "tz-\(identifier)",
                    city: rawCity,
                    country: countryName,
                    countryCode: countryCode,
                    timeZoneIdentifier: identifier
                )
            )
        }
        return result
    }()

    static func search(_ query: String) -> [WorldCity] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return curatedCities }
        let lowered = trimmed.lowercased()
        return allCities.filter {
            $0.city.lowercased().contains(lowered) ||
            $0.country.lowercased().contains(lowered) ||
            $0.timeZoneIdentifier.lowercased().contains(lowered)
        }
    }
}

final class LocationStore: ObservableObject {
    @Published var locations: [SavedLocation] {
        didSet { persistLocations() }
    }

    @Published var showCityNameInMenuBar: Bool {
        didSet { UserDefaults.standard.set(showCityNameInMenuBar, forKey: Self.showCityNameKey) }
    }

    private static let locationsKey = "savedLocations_v1"
    private static let showCityNameKey = "showCityNameInMenuBar_v1"
    private static let worldClockImportedKey = "worldClockImported_v1"

    init() {
        self.showCityNameInMenuBar = UserDefaults.standard.object(forKey: Self.showCityNameKey) as? Bool ?? true

        let hasImportedWorldClock = UserDefaults.standard.bool(forKey: Self.worldClockImportedKey)
        if !hasImportedWorldClock, let worldClockCities = Self.readWorldClockCities(), !worldClockCities.isEmpty {
            self.locations = worldClockCities
            UserDefaults.standard.set(true, forKey: Self.worldClockImportedKey)
            persistLocations()
            return
        }

        if let data = UserDefaults.standard.data(forKey: Self.locationsKey),
           let decoded = try? JSONDecoder().decode([SavedLocation].self, from: data),
           !decoded.isEmpty {
            self.locations = decoded
            sortPinnedFirst()
        } else {
            self.locations = Self.defaultFallbackLocations()
        }
    }

    /// Reads saved World Clock cities from macOS Clock (`com.apple.mobiletimer`).
    static func readWorldClockCities() -> [SavedLocation]? {
        guard let mobileTimer = UserDefaults(suiteName: "com.apple.mobiletimer"),
              let rawCities = mobileTimer.array(forKey: "cities") as? [[String: Any]] else {
            return nil
        }

        var imported: [SavedLocation] = []
        for (index, entry) in rawCities.enumerated() {
            guard let cityDict = entry["city"] as? [String: Any],
                  let name = cityDict["name"] as? String,
                  let tzIdentifier = cityDict["timeZone"] as? String,
                  TimeZone(identifier: tzIdentifier) != nil else {
                continue
            }
            let country = (cityDict["countryName"] as? String) ?? ""
            let countryCode = (cityDict["localeCode"] as? String) ?? ""
            imported.append(
                SavedLocation(
                    city: name,
                    country: country,
                    countryCode: countryCode,
                    timeZoneIdentifier: tzIdentifier,
                    showInMenuBar: index == 0
                )
            )
        }
        return imported.isEmpty ? nil : imported
    }

    private static func defaultFallbackLocations() -> [SavedLocation] {
        let localID = TimeZone.current.identifier
        var defaults: [SavedLocation] = []
        if localID != "Europe/London" {
            defaults.append(SavedLocation(city: "London", country: "United Kingdom", countryCode: "GB", timeZoneIdentifier: "Europe/London", showInMenuBar: true))
        }
        if localID != "America/New_York" {
            defaults.append(SavedLocation(city: "New York", country: "United States", countryCode: "US", timeZoneIdentifier: "America/New_York", showInMenuBar: defaults.isEmpty))
        }
        if localID != "Asia/Tokyo" {
            defaults.append(SavedLocation(city: "Tokyo", country: "Japan", countryCode: "JP", timeZoneIdentifier: "Asia/Tokyo", showInMenuBar: false))
        }
        return defaults
    }

    var menuBarLocations: [SavedLocation] {
        locations.filter(\.showInMenuBar)
    }

    func add(_ city: WorldCity, pinToMenuBar: Bool = true) {
        if let existingIndex = locations.firstIndex(where: { $0.city == city.city && $0.timeZoneIdentifier == city.timeZoneIdentifier }) {
            if pinToMenuBar {
                locations[existingIndex].showInMenuBar = true
                sortPinnedFirst()
            }
            return
        }
        let item = SavedLocation(
            city: city.city,
            country: city.country,
            countryCode: city.countryCode,
            timeZoneIdentifier: city.timeZoneIdentifier,
            showInMenuBar: pinToMenuBar
        )
        locations.append(item)
        sortPinnedFirst()
    }

    func toggleMenuBar(for id: UUID) {
        guard let index = locations.firstIndex(where: { $0.id == id }) else { return }
        locations[index].showInMenuBar.toggle()
        sortPinnedFirst()
    }

    private func sortPinnedFirst() {
        let pinned = locations.filter(\.showInMenuBar)
        let unpinned = locations.filter { !$0.showInMenuBar }
        locations = pinned + unpinned
    }

    func remove(id: UUID) {
        locations.removeAll { $0.id == id }
    }

    private func persistLocations() {
        if let data = try? JSONEncoder().encode(locations) {
            UserDefaults.standard.set(data, forKey: Self.locationsKey)
        }
    }
}
