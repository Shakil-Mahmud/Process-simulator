import CoreLocation
import Foundation

struct Station: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let nameJa: String
    let line: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
