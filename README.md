Project Description: A weather app built with SwiftUI using the Google Weather and Geocoding APIs that returns weather info for any city the user looks up.

How to Run:
1. Open Xcode
2. Click "File", then "New", then "Project"
3. Choose "iOS", then App
4. Settings:
   - Product Name: WeatherApp
   - Interface: SwiftUI
   - Language: Swift
5. Click 'Create'
   
   (If not done already, get an API key from Google Cloud Console)

6. Enable these 2 APIs (can do within the same API key):
   - Weather API 
   - Geocoding API 
7. Copy the Github files into your Xcode project
8. Open Models.swift and find this line: static let googleAPIKey = "YOUR_GOOGLE_API_KEY_HERE"
9. Replace YOUR_GOOGLE_API_KEY_HERE with your actual API key.
10. Add Location Permission in Xcode:
   1. Click your project in the navigator
   2. Select your target
   3. Go to Info tab
   4. Add a new row: "Privacy - Location When In Use Usage Description"
   5. Set value to: "We need your location to show you local weather."
11. Press 'Command + R' to build and run!

**Note: There is no requirements file because no libraries/packages needed to be installed.

*Made by Swati Sahu
*PM Accelerator description- The Product Manager Accelerator Program is designed to support PM professionals through every stage of their careers. From students looking for entry-level jobs to Directors looking to take on a leadership role, our program has helped over hundreds of students fulfill their career aspirations.
