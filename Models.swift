import Foundation

//API configuration
// ⚠️ IMPORTANT: replace with your actual Google API key!
struct APIConfig {
    static let googleAPIKey = "replace"
}

//simple forecast model (for our UI)
struct DayForecast: Identifiable {
    let id = UUID()
    let dayName: String
    let high: String
    let low: String
    let condition: String
}

//error types
enum WeatherError: LocalizedError {
    case invalidURL
    case locationNotFound
    case networkError
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .locationNotFound:
            return "Location not found. Please try a different search."
        case .networkError:
            return "Network error. Check your internet connection."
        case .permissionDenied:
            return "Location permission denied. Please enable in Settings."
        }
    }
}

//geocoding API response
struct GeocodingResponse: Codable {
    let results: [GeoResult]?
    let status: String?
}

struct GeoResult: Codable {
    let formattedAddress: String?
    let geometry: Geometry?
    let addressComponents: [AddressComponent]?
    
    enum CodingKeys: String, CodingKey {
        case formattedAddress = "formatted_address"
        case geometry
        case addressComponents = "address_components"
    }
}

struct AddressComponent: Codable {
    let longName: String?
    let shortName: String?
    let types: [String]?
    
    enum CodingKeys: String, CodingKey {
        case longName = "long_name"
        case shortName = "short_name"
        case types
    }
}

struct Geometry: Codable {
    let location: LatLng?
}

struct LatLng: Codable {
    let lat: Double
    let lng: Double
}

//current weather response
struct CurrentWeatherResponse: Codable {
    let temperature: Temperature?
    let feelsLikeTemperature: Temperature?
    let relativeHumidity: Int?
    let weatherCondition: WeatherCondition?
    let wind: Wind?
}

struct Temperature: Codable {
    let degrees: Double?
}

struct WeatherCondition: Codable {
    let description: WeatherDescription?
    let type: String?
}

struct WeatherDescription: Codable {
    let text: String?
}

struct Wind: Codable {
    let speed: WindSpeed?
    let direction: WindDirection?
}

struct WindSpeed: Codable {
    let value: Double?
}

struct WindDirection: Codable {
    let cardinal: String?
}

//forecast response
struct ForecastResponse: Codable {
    let forecastDays: [ForecastDay]?
}

struct ForecastDay: Codable {
    let displayDate: DisplayDate?
    let maxTemperature: Temperature?
    let minTemperature: Temperature?
    let daytimeForecast: DaytimeForecast?
}

struct DisplayDate: Codable {
    let year: Int?
    let month: Int?
    let day: Int?
}

struct DaytimeForecast: Codable {
    let weatherCondition: WeatherCondition?
}