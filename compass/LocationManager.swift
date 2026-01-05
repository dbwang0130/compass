//
//  LocationManager.swift
//  compass
//
//  Created on 2024
//

import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    @Published var location: CLLocation?
    @Published var heading: CLHeading?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: String?
    
    var latitude: Double {
        location?.coordinate.latitude ?? 0.0
    }
    
    var longitude: Double {
        location?.coordinate.longitude ?? 0.0
    }
    
    var altitude: Double {
        location?.altitude ?? 0.0
    }
    
    var horizontalAccuracy: Double {
        location?.horizontalAccuracy ?? -1.0
    }
    
    var verticalAccuracy: Double {
        location?.verticalAccuracy ?? -1.0
    }
    
    var magneticHeading: Double {
        heading?.magneticHeading ?? 0.0
    }
    
    var trueHeading: Double {
        heading?.trueHeading ?? 0.0
    }
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 1.0 // 每移动1米更新一次
    }
    
    func requestAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startUpdating() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            requestAuthorization()
            return
        }
        
        locationManager.startUpdatingLocation()
        
        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }
    }
    
    func stopUpdating() {
        locationManager.stopUpdatingLocation()
        locationManager.stopUpdatingHeading()
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startUpdating()
        case .denied, .restricted:
            locationError = String(localized: "location_permission_denied")
        case .notDetermined:
            requestAuthorization()
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let newLocation = locations.last else { return }
        location = newLocation
        locationError = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                locationError = String(localized: "location_service_denied")
            case .locationUnknown:
                locationError = String(localized: "unable_to_get_location")
            case .network:
                locationError = String(localized: "network_error")
            default:
                locationError = String(format: String(localized: "location_service_error"), clError.localizedDescription)
            }
        } else {
            locationError = String(format: String(localized: "unknown_error"), error.localizedDescription)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading
    }
}

