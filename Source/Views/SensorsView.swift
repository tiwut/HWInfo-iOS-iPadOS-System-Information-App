import SwiftUI

struct SensorsView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Screen Properties Card
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Image(systemName: "ipad")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                            .glowing(color: .red, radius: 6)
                        
                        VStack(alignment: .leading) {
                            Text("Display Details")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            Text("iPad Retina display parameters")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                        SpecRow(title: "Resolution", value: info.screenResolution)
                        SpecRow(title: "Retina Scale", value: String(format: "@%.0fx", info.screenScale))
                        SpecRow(title: "Refresh Rate (ProMotion)", value: "\(info.screenMaxRefreshRate) Hz")
                        SpecRow(title: "Brightness", value: String(format: "%.0f%%", info.screenBrightness * 100))
                    }
                }
                .glassCard(borderColor: .red.opacity(0.2))
                
                // Motion Sensors
                VStack(alignment: .leading, spacing: 15) {
                    Text("CoreMotion Telemetry")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    // Accelerometer
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "gauge")
                                .foregroundColor(.red)
                            Text("Accelerometer (Forces in G)")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.white)
                        }
                        
                        SensorVectorRow(label: "X (Pitch)", value: info.accelX, range: 2.0)
                        SensorVectorRow(label: "Y (Roll)", value: info.accelY, range: 2.0)
                        SensorVectorRow(label: "Z (Yaw)", value: info.accelZ, range: 2.0)
                    }
                    .padding()
                    .glassCard()
                    
                    // Gyroscope
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "gyroscope")
                                .foregroundColor(.orange)
                            Text("Gyroscope (Rotation rate rad/s)")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.white)
                        }
                        
                        SensorVectorRow(label: "X", value: info.gyroX, range: 5.0)
                        SensorVectorRow(label: "Y", value: info.gyroY, range: 5.0)
                        SensorVectorRow(label: "Z", value: info.gyroZ, range: 5.0)
                    }
                    .padding()
                    .glassCard()
                    
                    // Magnetometer
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "location.north.line")
                                .foregroundColor(.yellow)
                            Text("Magnetometer (Magnetic field μT)")
                                .font(.subheadline)
                                .bold()
                                .foregroundColor(.white)
                        }
                        
                        SensorVectorRow(label: "X", value: info.magX, range: 100.0)
                        SensorVectorRow(label: "Y", value: info.magY, range: 100.0)
                        SensorVectorRow(label: "Z", value: info.magZ, range: 100.0)
                    }
                    .padding()
                    .glassCard()
                }
                
                // Barometer Altimeter
                VStack(alignment: .leading, spacing: 15) {
                    Text("Altimeter Barometer (Environment)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Barometric Pressure")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(info.pressure > 0 ? String(format: "%.2f hPa", info.pressure) : "Sensor Unavailable")
                                .font(.title3)
                                .bold()
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Relative Altitude Change")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(info.pressure > 0 ? String(format: "%+.2f meters", info.relativeAltitude) : "Sensor Unavailable")
                                .font(.title3)
                                .bold()
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
}

struct SensorVectorRow: View {
    var label: String
    var value: Double
    var range: Double
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.gray)
                .frame(width: 70, alignment: .leading)
            
            GeometryReader { geo in
                let halfWidth = geo.size.width / 2.0
                let normalizedVal = min(max(value / range, -1.0), 1.0)
                let barWidth = abs(normalizedVal) * halfWidth
                
                ZStack(alignment: .center) {
                    // Background track
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.05))
                        .frame(height: 6)
                    
                    // Center tick mark
                    Rectangle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 2, height: 12)
                    
                    // Value block
                    HStack(spacing: 0) {
                        if normalizedVal < 0 {
                            Spacer()
                            RoundedRectangle(cornerRadius: 3)
                                .fill(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                                .frame(width: barWidth, height: 6)
                            Spacer().frame(width: halfWidth)
                        } else {
                            Spacer().frame(width: halfWidth)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing))
                                .frame(width: barWidth, height: 6)
                            Spacer()
                        }
                    }
                }
            }
            .frame(height: 12)
            
            Text(String(format: "%+7.3f", value))
                .font(.system(.caption, design: .monospaced))
                .bold()
                .foregroundColor(.white)
                .frame(width: 80, alignment: .trailing)
        }
    }
}
