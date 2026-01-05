//
//  CompassView.swift
//  compass
//
//  Created on 2024
//

import SwiftUI

struct CompassView: View {
    let heading: Double
    let size: CGFloat
    
    @State private var rotation: Double = 0
    @State private var previousHeading: Double = 0
    
    init(heading: Double, size: CGFloat = 300) {
        self.heading = heading
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // 指南针盘面（会旋转）
            ZStack {
                // 盘面背景
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: size, height: size)
                    .shadow(color: Color.primary.opacity(0.1), radius: 10, x: 0, y: 5)
                
                // 刻度线和方向标记容器
                GeometryReader { geometry in
                    let centerX = geometry.size.width / 2
                    let centerY = geometry.size.height / 2
                    let radius = min(centerX, centerY)
                    
                    ZStack {
                        // 刻度线和数字 - 每5度一个刻度
                        ForEach(0..<72) { index in
                            let angle = Double(index) * 5.0
                            let isMajor = index % 6 == 0  // 每30度一个长刻度
                            let isMedium = index % 3 == 0 && !isMajor  // 每15度一个中等刻度
                            
                            CompassTick(
                                angle: angle,
                                isMajor: isMajor,
                                isMedium: isMedium,
                                centerX: centerX,
                                centerY: centerY,
                                radius: radius
                            )
                            
                            // 每30度显示数字，但跳过0, 90, 180, 270度（这些位置显示字母）
                            if isMajor && !isCardinalDirection(angle) {
                                CompassDegreeLabel(
                                    angle: angle,
                                    centerX: centerX,
                                    centerY: centerY,
                                    radius: radius
                                )
                            }
                        }
                        
                        // 方向标记（N, E, S, W）
                        CompassDirectionMarkers(
                            centerX: centerX,
                            centerY: centerY,
                            radius: radius - 35
                        )
                    }
                }
                .frame(width: size, height: size)
            }
            .rotationEffect(.degrees(-rotation))
            
            // 中心十字准线（固定不旋转）
            CenterCrosshair()
                .frame(width: size * 0.15, height: size * 0.15)
            
            // 顶部固定指示线（固定不旋转）
            TopIndicatorLine()
                .frame(width: 4, height: size * 0.08)
                .offset(y: -size / 2 - size * 0.04)
        }
        .frame(width: size, height: size)
        .onChange(of: heading) { _, newHeading in
            let normalizedNew = normalizeAngle(newHeading)
            let normalizedPrev = normalizeAngle(previousHeading)
            
            // 计算角度差值，选择最短路径
            var delta = normalizedNew - normalizedPrev
            if delta > 180 {
                delta -= 360
            } else if delta < -180 {
                delta += 360
            }
            
            let targetRotation = rotation + delta
            
            withAnimation(.easeOut(duration: 0.3)) {
                rotation = targetRotation
            }
            
            previousHeading = newHeading
        }
        .onAppear {
            rotation = heading
            previousHeading = heading
        }
    }
    
    // 将角度标准化到0-360范围
    private func normalizeAngle(_ angle: Double) -> Double {
        var normalized = angle.truncatingRemainder(dividingBy: 360)
        if normalized < 0 {
            normalized += 360
        }
        return normalized
    }
    
    // 检查是否是基本方向（0, 90, 180, 270度），这些位置显示字母而不是数字
    private func isCardinalDirection(_ angle: Double) -> Bool {
        let normalized = Int(angle) % 360
        return normalized == 0 || normalized == 90 || normalized == 180 || normalized == 270
    }
}

struct CompassTick: View {
    let angle: Double
    let isMajor: Bool
    let isMedium: Bool
    let centerX: CGFloat
    let centerY: CGFloat
    let radius: CGFloat
    
    var body: some View {
        let tickLength: CGFloat = isMajor ? 20 : (isMedium ? 12 : 6)
        let tickWidth: CGFloat = isMajor ? 2 : (isMedium ? 1.5 : 1)
        
        let angleInRadians = angle * .pi / 180 - .pi / 2
        let cosValue = cos(angleInRadians)
        let sinValue = sin(angleInRadians)
        let innerRadius = radius - tickLength
        
        Path { path in
            let startPoint = CGPoint(
                x: centerX + innerRadius * cosValue,
                y: centerY + innerRadius * sinValue
            )
            let endPoint = CGPoint(
                x: centerX + radius * cosValue,
                y: centerY + radius * sinValue
            )
            
            path.move(to: startPoint)
            path.addLine(to: endPoint)
        }
        .stroke(Color.primary, lineWidth: tickWidth)
    }
}

struct CompassDegreeLabel: View {
    let angle: Double
    let centerX: CGFloat
    let centerY: CGFloat
    let radius: CGFloat
    
    var body: some View {
        let angleInRadians = angle * .pi / 180 - .pi / 2
        let labelRadius = radius - 35
        let offsetX = labelRadius * cos(angleInRadians)
        let offsetY = labelRadius * sin(angleInRadians)
        
        // 将角度转换为0-360度显示
        let displayAngle = Int(angle) % 360
        
        Text("\(displayAngle)")
            .font(.system(size: 14, weight: .medium, design: .rounded))
            .foregroundColor(.primary)
            .position(x: centerX + offsetX, y: centerY + offsetY)
    }
}

struct CompassDirectionMarkers: View {
    let centerX: CGFloat
    let centerY: CGFloat
    let radius: CGFloat
    
    var body: some View {
        ZStack {
            // N标记带红色三角形指针
            VStack(spacing: 0) {
                Triangle()
                    .fill(Color.red)
                    .frame(width: 10, height: 8)
                Text("N")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.red)
            }
            .position(
                x: centerX + radius * cos(0 * .pi / 180 - .pi / 2),
                y: centerY + radius * sin(0 * .pi / 180 - .pi / 2)
            )
            
            DirectionMarker(text: "E", angle: 90, centerX: centerX, centerY: centerY, radius: radius, color: .primary)
            DirectionMarker(text: "S", angle: 180, centerX: centerX, centerY: centerY, radius: radius, color: .primary)
            DirectionMarker(text: "W", angle: 270, centerX: centerX, centerY: centerY, radius: radius, color: .primary)
        }
    }
}

struct DirectionMarker: View {
    let text: String
    let angle: Double
    let centerX: CGFloat
    let centerY: CGFloat
    let radius: CGFloat
    let color: Color
    
    var body: some View {
        let angleInRadians = angle * .pi / 180 - .pi / 2
        let offsetX = radius * cos(angleInRadians)
        let offsetY = radius * sin(angleInRadians)
        
        Text(text)
            .font(.system(size: 22, weight: .bold, design: .rounded))
            .foregroundColor(color)
            .position(x: centerX + offsetX, y: centerY + offsetY)
    }
}

struct CenterCrosshair: View {
    var body: some View {
        ZStack {
            // 中心灰色圆
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 40, height: 40)
            
            // 十字准线
            HStack {
                Rectangle()
                    .fill(Color.primary.opacity(0.3))
                    .frame(width: 1)
                Spacer()
                Rectangle()
                    .fill(Color.primary.opacity(0.3))
                    .frame(width: 1)
            }
            .frame(width: 50, height: 1)
            
            VStack {
                Rectangle()
                    .fill(Color.primary.opacity(0.3))
                    .frame(height: 1)
                Spacer()
                Rectangle()
                    .fill(Color.primary.opacity(0.3))
                    .frame(height: 1)
            }
            .frame(width: 1, height: 50)
        }
    }
}

struct TopIndicatorLine: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary)
    }
}


struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// 方向文字辅助函数
func directionText(from heading: Double) -> String {
    let directions = ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE",
                     "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
    let index = Int((heading + 11.25) / 22.5) % 16
    return directions[index]
}

#Preview {
    CompassView(heading: 45)
        .padding()
}

