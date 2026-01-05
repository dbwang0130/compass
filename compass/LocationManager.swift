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
            locationError = "位置权限被拒绝，请在设置中允许位置访问"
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
                locationError = "位置服务被拒绝"
            case .locationUnknown:
                locationError = "无法获取位置信息"
            case .network:
                locationError = "网络错误，请检查网络连接"
            default:
                locationError = "位置服务错误: \(clError.localizedDescription)"
            }
        } else {
            locationError = "未知错误: \(error.localizedDescription)"
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading
    }
}

