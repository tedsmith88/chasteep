//
//  TeaOriginCoordinates.swift
//  ChaSteep
//
//  Created by Fedor Overchenko on 01/07/2026.
//

import MapKit

struct TeaOriginCoordinate {
    let country: String
    let region: String
    let coordinate: CLLocationCoordinate2D
    let teaNames: [String]
}

// MARK: - Coordinate Lookup
func coordinateForOrigin(country: String, region: String) -> CLLocationCoordinate2D? {
    let key = "\(country.lowercased())|\(region.lowercased())"

    let coordinates: [String: CLLocationCoordinate2D] = [
        // China
        "china|wuyi mountains": CLLocationCoordinate2D(latitude: 27.72, longitude: 117.68),
        "china|fujian": CLLocationCoordinate2D(latitude: 26.10, longitude: 119.30),
        "china|yunnan": CLLocationCoordinate2D(latitude: 25.04, longitude: 101.00),
        "china|zhejiang": CLLocationCoordinate2D(latitude: 30.27, longitude: 120.15),
        "china|anhui": CLLocationCoordinate2D(latitude: 31.86, longitude: 117.28),
        "china|hunan": CLLocationCoordinate2D(latitude: 28.23, longitude: 112.47),
        "china|sichuan": CLLocationCoordinate2D(latitude: 30.57, longitude: 104.07),
        "china|guangdong": CLLocationCoordinate2D(latitude: 23.13, longitude: 113.26),
        "china|": CLLocationCoordinate2D(latitude: 35.86, longitude: 104.20),

        // Japan
        "japan|uji": CLLocationCoordinate2D(latitude: 34.89, longitude: 135.80),
        "japan|shizuoka": CLLocationCoordinate2D(latitude: 34.98, longitude: 138.38),
        "japan|kagoshima": CLLocationCoordinate2D(latitude: 31.60, longitude: 130.56),
        "japan|kyoto": CLLocationCoordinate2D(latitude: 35.01, longitude: 135.76),
        "japan|": CLLocationCoordinate2D(latitude: 36.20, longitude: 138.25),

        // Taiwan
        "taiwan|alishan": CLLocationCoordinate2D(latitude: 23.51, longitude: 120.80),
        "taiwan|nantou": CLLocationCoordinate2D(latitude: 23.92, longitude: 120.69),
        "taiwan|": CLLocationCoordinate2D(latitude: 23.70, longitude: 121.00),

        // India
        "india|darjeeling": CLLocationCoordinate2D(latitude: 27.04, longitude: 88.26),
        "india|assam": CLLocationCoordinate2D(latitude: 26.20, longitude: 92.93),
        "india|nilgiri": CLLocationCoordinate2D(latitude: 11.40, longitude: 76.70),
        "india|": CLLocationCoordinate2D(latitude: 20.59, longitude: 78.96),

        // Sri Lanka
        "sri lanka|": CLLocationCoordinate2D(latitude: 7.87, longitude: 80.77),
        "sri lanka|nuwara eliya": CLLocationCoordinate2D(latitude: 6.97, longitude: 80.78),

        // Nepal
        "nepal|": CLLocationCoordinate2D(latitude: 28.39, longitude: 84.12),
        "nepal|ilam": CLLocationCoordinate2D(latitude: 26.91, longitude: 87.93),

        // Kenya
        "kenya|": CLLocationCoordinate2D(latitude: -0.02, longitude: 37.91),

        // Turkey
        "turkey|rize": CLLocationCoordinate2D(latitude: 41.02, longitude: 40.52),
        "turkey|": CLLocationCoordinate2D(latitude: 38.96, longitude: 35.24),

        // Georgia (country)
        "georgia|": CLLocationCoordinate2D(latitude: 42.31, longitude: 43.36),

        // Vietnam
        "vietnam|": CLLocationCoordinate2D(latitude: 14.06, longitude: 108.28),

        // Indonesia
        "indonesia|java": CLLocationCoordinate2D(latitude: -7.61, longitude: 110.71),
        "indonesia|": CLLocationCoordinate2D(latitude: -0.79, longitude: 113.92),
    ]

    // Try exact match first, then country-only fallback
    if let exact = coordinates[key] { return exact }
    let countryKey = "\(country.lowercased())|"
    return coordinates[countryKey]
}
