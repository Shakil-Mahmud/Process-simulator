import Foundation

/// A curated starter set of real Japanese stations.
///
/// Coordinates are approximate (station-entrance precision, a few tens of
/// meters), which is sufficient for the geofenced arrival/departure
/// detection used by `LocationSpeedManager` (150m trigger radius) but is
/// NOT survey-grade. Swap in an authoritative dataset (e.g. an ekidata.jp
/// export) before shipping.
enum StationDatabase {

    // MARK: Yamanote Line (JR East) — dense urban loop, low top speed,
    // frequent stops. Great for short, high-frequency rounds.
    static let yamanote: [Station] = [
        Station(id: "JY01", name: "Tokyo", nameJa: "東京", line: "Yamanote", latitude: 35.6812, longitude: 139.7671),
        Station(id: "JY02", name: "Kanda", nameJa: "神田", line: "Yamanote", latitude: 35.6918, longitude: 139.7709),
        Station(id: "JY03", name: "Akihabara", nameJa: "秋葉原", line: "Yamanote", latitude: 35.6984, longitude: 139.7731),
        Station(id: "JY04", name: "Okachimachi", nameJa: "御徒町", line: "Yamanote", latitude: 35.7075, longitude: 139.7746),
        Station(id: "JY05", name: "Ueno", nameJa: "上野", line: "Yamanote", latitude: 35.7141, longitude: 139.7774),
        Station(id: "JY06", name: "Uguisudani", nameJa: "鶯谷", line: "Yamanote", latitude: 35.7207, longitude: 139.7787),
        Station(id: "JY07", name: "Nippori", nameJa: "日暮里", line: "Yamanote", latitude: 35.7281, longitude: 139.7709),
        Station(id: "JY08", name: "Nishi-Nippori", nameJa: "西日暮里", line: "Yamanote", latitude: 35.7322, longitude: 139.7668),
        Station(id: "JY09", name: "Tabata", nameJa: "田端", line: "Yamanote", latitude: 35.7379, longitude: 139.7607),
        Station(id: "JY10", name: "Komagome", nameJa: "駒込", line: "Yamanote", latitude: 35.7364, longitude: 139.7469),
        Station(id: "JY11", name: "Sugamo", nameJa: "巣鴨", line: "Yamanote", latitude: 35.7333, longitude: 139.7391),
        Station(id: "JY12", name: "Otsuka", nameJa: "大塚", line: "Yamanote", latitude: 35.7317, longitude: 139.7286),
        Station(id: "JY13", name: "Ikebukuro", nameJa: "池袋", line: "Yamanote", latitude: 35.7295, longitude: 139.7109),
        Station(id: "JY14", name: "Mejiro", nameJa: "目白", line: "Yamanote", latitude: 35.7211, longitude: 139.7061),
        Station(id: "JY15", name: "Takadanobaba", nameJa: "高田馬場", line: "Yamanote", latitude: 35.7128, longitude: 139.7036),
        Station(id: "JY16", name: "Shin-Okubo", nameJa: "新大久保", line: "Yamanote", latitude: 35.7010, longitude: 139.7003),
        Station(id: "JY17", name: "Shinjuku", nameJa: "新宿", line: "Yamanote", latitude: 35.6896, longitude: 139.7006),
        Station(id: "JY18", name: "Yoyogi", nameJa: "代々木", line: "Yamanote", latitude: 35.6830, longitude: 139.7020),
        Station(id: "JY19", name: "Harajuku", nameJa: "原宿", line: "Yamanote", latitude: 35.6702, longitude: 139.7027),
        Station(id: "JY20", name: "Shibuya", nameJa: "渋谷", line: "Yamanote", latitude: 35.6580, longitude: 139.7016),
        Station(id: "JY21", name: "Ebisu", nameJa: "恵比寿", line: "Yamanote", latitude: 35.6467, longitude: 139.7101),
        Station(id: "JY22", name: "Meguro", nameJa: "目黒", line: "Yamanote", latitude: 35.6339, longitude: 139.7157),
        Station(id: "JY23", name: "Gotanda", nameJa: "五反田", line: "Yamanote", latitude: 35.6262, longitude: 139.7237),
        Station(id: "JY24", name: "Osaki", nameJa: "大崎", line: "Yamanote", latitude: 35.6197, longitude: 139.7285),
        Station(id: "JY25", name: "Shinagawa", nameJa: "品川", line: "Yamanote", latitude: 35.6285, longitude: 139.7388),
        Station(id: "JY26", name: "Tamachi", nameJa: "田町", line: "Yamanote", latitude: 35.6455, longitude: 139.7476),
        Station(id: "JY27", name: "Hamamatsucho", nameJa: "浜松町", line: "Yamanote", latitude: 35.6553, longitude: 139.7570),
        Station(id: "JY28", name: "Shimbashi", nameJa: "新橋", line: "Yamanote", latitude: 35.6663, longitude: 139.7580),
        Station(id: "JY29", name: "Yurakucho", nameJa: "有楽町", line: "Yamanote", latitude: 35.6751, longitude: 139.7634),
    ]

    // MARK: Tokaido Shinkansen — long, very high speed segments (up to
    // ~285 km/h), perfect for showing off the speed-scaled difficulty curve.
    static let tokaidoShinkansen: [Station] = [
        Station(id: "SK01", name: "Tokyo", nameJa: "東京", line: "Tokaido Shinkansen", latitude: 35.6812, longitude: 139.7671),
        Station(id: "SK02", name: "Shinagawa", nameJa: "品川", line: "Tokaido Shinkansen", latitude: 35.6285, longitude: 139.7388),
        Station(id: "SK03", name: "Shin-Yokohama", nameJa: "新横浜", line: "Tokaido Shinkansen", latitude: 35.5079, longitude: 139.6169),
        Station(id: "SK04", name: "Nagoya", nameJa: "名古屋", line: "Tokaido Shinkansen", latitude: 35.1709, longitude: 136.8815),
        Station(id: "SK05", name: "Kyoto", nameJa: "京都", line: "Tokaido Shinkansen", latitude: 34.9858, longitude: 135.7588),
        Station(id: "SK06", name: "Shin-Osaka", nameJa: "新大阪", line: "Tokaido Shinkansen", latitude: 34.7333, longitude: 135.5002),
    ]

    // MARK: Osaka Loop Line
    static let osakaLoop: [Station] = [
        Station(id: "OL01", name: "Osaka", nameJa: "大阪", line: "Osaka Loop", latitude: 34.7024, longitude: 135.4959),
        Station(id: "OL02", name: "Tenma", nameJa: "天満", line: "Osaka Loop", latitude: 34.6969, longitude: 135.5133),
        Station(id: "OL03", name: "Kyobashi", nameJa: "京橋", line: "Osaka Loop", latitude: 34.6969, longitude: 135.5342),
        Station(id: "OL04", name: "Tsuruhashi", nameJa: "鶴橋", line: "Osaka Loop", latitude: 34.6656, longitude: 135.5292),
        Station(id: "OL05", name: "Tennoji", nameJa: "天王寺", line: "Osaka Loop", latitude: 34.6457, longitude: 135.5136),
        Station(id: "OL06", name: "Namba (JR)", nameJa: "難波", line: "Osaka Loop", latitude: 34.6598, longitude: 135.4993),
    ]

    static var all: [Station] {
        yamanote + tokaidoShinkansen + osakaLoop
    }

    static func station(withID id: String) -> Station? {
        all.first { $0.id == id }
    }

    /// Ordered stops for a given line, used to suggest the "next station"
    /// as a default destination once an origin is picked.
    static func line(named line: String) -> [Station] {
        switch line {
        case "Yamanote": return yamanote
        case "Tokaido Shinkansen": return tokaidoShinkansen
        case "Osaka Loop": return osakaLoop
        default: return []
        }
    }
}
