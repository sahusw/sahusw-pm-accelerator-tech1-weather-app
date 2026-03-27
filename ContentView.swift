import SwiftUI
import CoreLocation

struct ContentView: View {
    //state vars
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    
    //curr weather data
    @State private var locationName = ""
    @State private var temperature = ""
    @State private var condition = ""
    @State private var humidity = ""
    @State private var windSpeed = ""
    @State private var feelsLike = ""
    
    //5-day forecast data
    @State private var forecast: [DayForecast] = []
    
    //getting user's location
    @StateObject private var locationManager = LocationManager()
    
    //body
    var body: some View {
        NavigationStack {
            ZStack {
                //bg color
                Color.blue.opacity(0.1)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        //search bar
                        searchBar
                        
                        //error message
                        if !errorMessage.isEmpty {
                            errorView
                        }
                        
                        //loading indicator
                        if isLoading {
                            ProgressView("Loading weather...")
                                .padding()
                        }
                        
                        //weather display (only show if we have data)
                        if !locationName.isEmpty && !isLoading {
                            currentWeatherCard
                            forecastSection
                            footerView
                        }
                        
                        //instructions (show when no data)
                        if locationName.isEmpty && !isLoading {
                            instructionsView
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("🌤️ Weather")
        }
    }
    
    var footerView: some View {
        VStack(spacing: 4) {
            Text("Developed by Swati Sahu")
                .font(.caption)
                .fontWeight(.medium)
            Text("PM Accelerator")
                .font(.caption2)
        }
        .foregroundColor(.gray)
        .padding(.top, 20)
    }
    
    //search bar
    var searchBar: some View {
        VStack(spacing: 12) {
            //text field for location input
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Enter city, zip code, or address", text: $searchText)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        searchWeather()
                    }
                
                //clear button
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            .shadow(radius: 2)
            
            //buttons
            HStack(spacing: 12) {
                //search button
                Button {
                    searchWeather()
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Search")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(searchText.isEmpty || isLoading)
                
                //current location button
                Button {
                    useCurrentLocation()
                } label: {
                    HStack {
                        Image(systemName: "location.fill")
                        Text("My Location")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                .disabled(isLoading)
            }
        }
    }
    
    //error view
    var errorView: some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(errorMessage)
                .foregroundColor(.red)
            Spacer()
            Button("✕") {
                errorMessage = ""
            }
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(10)
    }
    
    //current weather card
    var currentWeatherCard: some View {
        VStack(spacing: 16) {
            //location name
            Text(locationName)
                .font(.title)
                .fontWeight(.bold)
            
            //weather icon (using SF symbols)
            Image(systemName: getWeatherIcon(for: condition))
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            //temperature
            Text(temperature)
                .font(.system(size: 60, weight: .thin))
            
            //condition
            Text(condition)
                .font(.title2)
                .foregroundColor(.gray)
            
            //details row
            HStack(spacing: 30) {
                //feels like
                VStack {
                    Image(systemName: "thermometer")
                    Text("Feels Like")
                        .font(.caption)
                    Text(feelsLike)
                        .fontWeight(.semibold)
                }
                
                //humidity
                VStack {
                    Image(systemName: "humidity.fill")
                    Text("Humidity")
                        .font(.caption)
                    Text(humidity)
                        .fontWeight(.semibold)
                }
                
                //wind
                VStack {
                    Image(systemName: "wind")
                    Text("Wind")
                        .font(.caption)
                    Text(windSpeed)
                        .fontWeight(.semibold)
                }
            }
            .padding(.top, 8)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 5)
    }
    
    //forecast section
    var forecastSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("5-Day Forecast")
                .font(.headline)
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                ForEach(forecast) { day in
                    HStack {
                        //day name
                        Text(day.dayName)
                            .frame(width: 80, alignment: .leading)
                        
                        //weather icon
                        Image(systemName: getWeatherIcon(for: day.condition))
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        
                        Spacer()
                        
                        //high temp
                        Text(day.high)
                            .fontWeight(.semibold)
                        
                        Text("/")
                            .foregroundColor(.gray)
                        
                        //low temp
                        Text(day.low)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    
                    if day.id != forecast.last?.id {
                        Divider()
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(15)
            .shadow(radius: 3)
        }
    }
    
    //instructions view
    var instructionsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Welcome to Weather App!")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Search for a location to see the weather")
                .foregroundColor(.gray)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("You can search by:")
                    .fontWeight(.medium)
                Text("• City name (e.g., New York)")
                Text("• Zip code (e.g., 10001)")
                Text("• Full address")
                Text("• Landmark (e.g., Eiffel Tower)")
            }
            .font(.subheadline)
            .foregroundColor(.gray)
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            
            Spacer()
                .frame(height: 30)
            
            VStack(spacing: 8) {
                Text("Developed by Swati Sahu")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Text("PM Accelerator")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.gray)
                
                Text("Our Product Manager Accelerator community are ambitious and committed. Through our program they have learnt, honed and developed new PM and leadership skills, giving them a strong foundation for their future endeavors.")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
        }
        .padding(.top, 40)
    }
    
    //helper functions
    
    func celsiusToFahrenheit(_ celsius: Double) -> Int {
        return Int((celsius * 9/5) + 32)
    }
    
    func kmToMiles(_ km: Double) -> Int {
        return Int(km * 0.621371)
    }
    
    //get SF symbol name for weather condition
    func getWeatherIcon(for condition: String) -> String {
        let lowercased = condition.lowercased()
        
        if lowercased.contains("clear") || lowercased.contains("sunny") {
            return "sun.max.fill"
        } else if lowercased.contains("partly") {
            return "cloud.sun.fill"
        } else if lowercased.contains("cloud") || lowercased.contains("overcast") {
            return "cloud.fill"
        } else if lowercased.contains("rain") || lowercased.contains("drizzle") {
            return "cloud.rain.fill"
        } else if lowercased.contains("thunder") || lowercased.contains("storm") {
            return "cloud.bolt.rain.fill"
        } else if lowercased.contains("snow") {
            return "cloud.snow.fill"
        } else if lowercased.contains("fog") || lowercased.contains("mist") {
            return "cloud.fog.fill"
        } else {
            return "cloud.fill"
        }
    }
    
    //search for weather by location name
    func searchWeather() {
        guard !searchText.isEmpty else { return }
        
        isLoading = true
        errorMessage = ""
        
        //convert the location to coordinates using Geocoding API
        Task {
            do {
                let coordinates = try await geocodeLocation(searchText)
                try await fetchWeather(lat: coordinates.lat, lon: coordinates.lon)
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
    
    //use current device location
    func useCurrentLocation() {
        isLoading = true
        errorMessage = ""
        
        locationManager.requestLocation { result in
            switch result {
            case .success(let location):
                Task {
                    do {
                        let cityName = try await reverseGeocodeLocation(lat: location.latitude, lon: location.longitude)
                        await MainActor.run {
                            searchText = cityName
                            locationName = cityName
                        }
                        try await fetchWeather(lat: location.latitude, lon: location.longitude)
                    } catch {
                        await MainActor.run {
                            errorMessage = error.localizedDescription
                            isLoading = false
                        }
                    }
                }
            case .failure(let error):
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    //reverse geocode coordinates to get city name
    func reverseGeocodeLocation(lat: Double, lon: Double) async throws -> String {
        let apiKey = APIConfig.googleAPIKey
        let urlString = "https://maps.googleapis.com/maps/api/geocode/json?latlng=\(lat),\(lon)&key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        
        guard response.status == "OK",
              let result = response.results?.first else {
            return "Current Location"
        }
        
        if let components = result.addressComponents {
            for component in components {
                if let types = component.types {
                    if types.contains("locality") {
                        return component.longName ?? "Current Location"
                    }
                }
            }
            for component in components {
                if let types = component.types {
                    if types.contains("administrative_area_level_2") {
                        return component.longName ?? "Current Location"
                    }
                }
            }
        }
        
        return result.formattedAddress ?? "Current Location"
    }
    
    //convert address to coordinates
    func geocodeLocation(_ address: String) async throws -> (lat: Double, lon: Double) {
        let apiKey = APIConfig.googleAPIKey
        let encodedAddress = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? address
        let urlString = "https://maps.googleapis.com/maps/api/geocode/json?address=\(encodedAddress)&key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        
        guard response.status == "OK",
              let result = response.results?.first,
              let location = result.geometry?.location else {
            throw WeatherError.locationNotFound
        }
        
        //update location name
        await MainActor.run {
            locationName = result.formattedAddress ?? address
        }
        
        return (location.lat, location.lng)
    }
    
    //fetch weather data from Google Weather API
    func fetchWeather(lat: Double, lon: Double) async throws {
        let apiKey = APIConfig.googleAPIKey
        
        //fetch current conditions
        let currentURL = "https://weather.googleapis.com/v1/currentConditions:lookup?key=\(apiKey)&location.latitude=\(lat)&location.longitude=\(lon)"
        
        guard let url1 = URL(string: currentURL) else {
            throw WeatherError.invalidURL
        }
        
        let (data1, _) = try await URLSession.shared.data(from: url1)
        let current = try JSONDecoder().decode(CurrentWeatherResponse.self, from: data1)
        
        //fetch 5-day forecast
        let forecastURL = "https://weather.googleapis.com/v1/forecast/days:lookup?key=\(apiKey)&location.latitude=\(lat)&location.longitude=\(lon)&days=5"
        
        guard let url2 = URL(string: forecastURL) else {
            throw WeatherError.invalidURL
        }
        
        let (data2, _) = try await URLSession.shared.data(from: url2)
        let forecastResponse = try JSONDecoder().decode(ForecastResponse.self, from: data2)
        
        //update UI on main thread
        await MainActor.run {
            //curr weather
            if let temp = current.temperature?.degrees {
                let fahrenheit = celsiusToFahrenheit(temp)
                temperature = "\(fahrenheit)°F"
            }
            if let feels = current.feelsLikeTemperature?.degrees {
                let fahrenheit = celsiusToFahrenheit(feels)
                feelsLike = "\(fahrenheit)°F"
            }
            condition = current.weatherCondition?.description?.text ?? "Unknown"
            if let hum = current.relativeHumidity {
                humidity = "\(hum)%"
            }
            if let wind = current.wind?.speed?.value {
                let mph = kmToMiles(wind)
                windSpeed = "\(mph) mph"
            }
            
            //forecast
            forecast = []
            if let days = forecastResponse.forecastDays {
                for (index, day) in days.prefix(5).enumerated() {
                    let dayName = index == 0 ? "Today" : getDayName(from: day.displayDate)
                    let high = day.maxTemperature?.degrees.map { "\(celsiusToFahrenheit($0))°" } ?? "--"
                    let low = day.minTemperature?.degrees.map { "\(celsiusToFahrenheit($0))°" } ?? "--"
                    let cond = day.daytimeForecast?.weatherCondition?.description?.text ?? "Unknown"
                    
                    forecast.append(DayForecast(
                        dayName: dayName,
                        high: high,
                        low: low,
                        condition: cond
                    ))
                }
            }
            
            isLoading = false
        }
    }
    
    //get day name from date
    func getDayName(from date: DisplayDate?) -> String {
        guard let date = date,
              let year = date.year,
              let month = date.month,
              let day = date.day else {
            return "Unknown"
        }
        
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        
        if let date = Calendar.current.date(from: components) {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            return formatter.string(from: date)
        }
        return "Unknown"
    }
}

//preview
#Preview {
    ContentView()
}