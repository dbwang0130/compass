//
//  ContentView.swift
//  compass
//
//  Created by 肖宇明 on 2026/1/5.
//

import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // 指南针视图和方向信息
                VStack(spacing: 12) {
                    // 指南针视图
                    CompassView(
                        heading: locationManager.magneticHeading,
                        size: min(geometry.size.width - 60, min(geometry.size.height * 0.4, 280))
                    )
                    
                    // 方向信息
                    VStack(spacing: 6) {
                        Text("\(Int(locationManager.magneticHeading))°")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .contentTransition(.numericText())
                        
                        Text(directionText(from: locationManager.magneticHeading))
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                            .contentTransition(.identity)
                    }
                    .animation(.easeOut(duration: 0.2), value: locationManager.magneticHeading)
                }
                .padding(.top, max(20, geometry.safeAreaInsets.top))
                .padding(.bottom, 16)
                
                Spacer(minLength: 8)
                
                // 位置信息卡片
                VStack(spacing: 12) {
                    // 经纬度
                    InfoRow(
                        title: "位置",
                        value: formatCoordinate(
                            latitude: locationManager.latitude,
                            longitude: locationManager.longitude
                        ),
                        icon: "location.fill"
                    )
                    
                    Divider()
                    
                    // 海拔高度
                    InfoRow(
                        title: "海拔",
                        value: formatAltitude(locationManager.altitude),
                        icon: "mountain.2.fill"
                    )
                    
                    if locationManager.verticalAccuracy >= 0 {
                        Text("精度: ±\(Int(locationManager.verticalAccuracy)) 米")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 42)
                    }
                    
                    Divider()
                    
                    // 精度信息
                    if locationManager.horizontalAccuracy >= 0 {
                        InfoRow(
                            title: "水平精度",
                            value: "±\(Int(locationManager.horizontalAccuracy)) 米",
                            icon: "scope"
                        )
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .padding(.horizontal, 20)
                .padding(.bottom, max(20, geometry.safeAreaInsets.bottom))
                
                // 错误信息
                if let error = locationManager.locationError {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                }
                
                // 权限提示
                if locationManager.authorizationStatus == .notDetermined ||
                   locationManager.authorizationStatus == .denied {
                    VStack(spacing: 8) {
                        Image(systemName: "location.slash")
                            .font(.system(size: 32))
                            .foregroundColor(.secondary)
                        
                        Text("需要位置权限")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text("请在设置中允许位置访问")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("请求权限") {
                            locationManager.requestAuthorization()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .padding(.top, 4)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.bottom, max(20, geometry.safeAreaInsets.bottom))
                }
            }
        }
        .preferredColorScheme(nil) // 支持系统深色模式
        .onAppear {
            locationManager.startUpdating()
        }
        .onDisappear {
            locationManager.stopUpdating()
        }
    }
    
    // 格式化坐标（度分秒格式）
    private func formatCoordinate(latitude: Double, longitude: Double) -> String {
        let absLat = abs(latitude)
        let latDegrees = Int(absLat)
        let latDecimal = absLat - Double(latDegrees)
        let latMinutes = Int(latDecimal * 60)
        let latMinutesDecimal = latDecimal * 60 - Double(latMinutes)
        let latSeconds = Int(latMinutesDecimal * 60)
        let latDirection = latitude >= 0 ? "N" : "S"
        
        let absLon = abs(longitude)
        let lonDegrees = Int(absLon)
        let lonDecimal = absLon - Double(lonDegrees)
        let lonMinutes = Int(lonDecimal * 60)
        let lonMinutesDecimal = lonDecimal * 60 - Double(lonMinutes)
        let lonSeconds = Int(lonMinutesDecimal * 60)
        let lonDirection = longitude >= 0 ? "E" : "W"
        
        return String(format: "%d°%d'%d\" %@\n%d°%d'%d\" %@",
                     latDegrees, latMinutes, latSeconds, latDirection,
                     lonDegrees, lonMinutes, lonSeconds, lonDirection)
    }
    
    // 格式化海拔
    private func formatAltitude(_ altitude: Double) -> String {
        if altitude == 0.0 && locationManager.verticalAccuracy < 0 {
            return "未获取"
        }
        // 处理负海拔（如死海等地区）
        let sign = altitude < 0 ? "-" : ""
        return String(format: "%@%.1f 米", sign, abs(altitude))
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    ContentView()
}
