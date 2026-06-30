import SwiftUI

struct BatteryView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Battery Visual Cell Card
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Image(systemName: "battery.100")
                            .font(.largeTitle)
                            .foregroundColor(.green)
                            .glowing(color: .green, radius: 6)
                        
                        VStack(alignment: .leading) {
                            Text("Power Management")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            Text("Battery state and device thermal status")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack(spacing: 30) {
                        // Custom Battery Icon
                        ZStack(alignment: .leading) {
                            // Battery Body
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white.opacity(0.2), lineWidth: 4)
                                .frame(width: 140, height: 75)
                            
                            // Battery Tip
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 8, height: 25)
                                .offset(x: 140)
                            
                            // Battery Fill
                            let level = info.batteryLevel >= 0 ? CGFloat(info.batteryLevel) : 0.0
                            RoundedRectangle(cornerRadius: 10)
                                .fill(batteryFillGradient())
                                .frame(width: max(0, 130 * level), height: 65)
                                .offset(x: 5)
                                .glowing(color: batteryColor(), radius: level > 0 ? 3 : 0)
                            
                            // Bolt Indicator if charging
                            if info.batteryState == .charging {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(.white)
                                    .glowing(color: .yellow, radius: 10)
                                    .frame(width: 140, height: 75)
                            }
                        }
                        .padding(.trailing, 10)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            let percent = info.batteryLevel >= 0 ? String(format: "%.0f%%", info.batteryLevel * 100) : "Unknown"
                            Text("Level: \(percent)")
                                .font(.system(.title, design: .rounded))
                                .bold()
                                .foregroundColor(.white)
                            
                            Text("Status: \(batteryStateText())")
                                .font(.headline)
                                .foregroundColor(info.batteryState == .charging ? .green : .gray)
                            
                            Text(info.isLowPowerMode ? "Low Power Mode Enabled" : "Normal Power Mode")
                                .font(.subheadline)
                                .foregroundColor(info.isLowPowerMode ? .yellow : .gray)
                        }
                    }
                    .padding(.vertical, 10)
                }
                .glassCard(borderColor: .green.opacity(0.2))
                
                // Thermal State Card
                VStack(alignment: .leading, spacing: 15) {
                    Text("Thermal & System Temperature")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HStack(spacing: 15) {
                        Image(systemName: "thermometer.medium")
                            .font(.largeTitle)
                            .foregroundColor(thermalColor())
                            .glowing(color: thermalColor(), radius: 4)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Device Thermal State: \(thermalStateText())")
                                .font(.title3)
                                .bold()
                                .foregroundColor(.white)
                            
                            Text(thermalDescription())
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .glassCard(borderColor: thermalColor().opacity(0.2))
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
    
    private func batteryStateText() -> String {
        switch info.batteryState {
        case .unplugged: return "Discharging (Unplugged)"
        case .charging: return "Charging"
        case .full: return "Full (Connected)"
        case .unknown: return "Unknown"
        @unknown default: return "Unknown"
        }
    }
    
    private func batteryColor() -> Color {
        if info.batteryState == .charging { return .green }
        if info.batteryLevel < 0.2 { return .red }
        if info.batteryLevel < 0.5 { return .yellow }
        return .green
    }
    
    private func batteryFillGradient() -> LinearGradient {
        if info.batteryState == .charging {
            return Theme.Gradients.battery
        } else if info.batteryLevel < 0.2 {
            return LinearGradient(colors: [.red, Color(red: 0.8, green: 0, blue: 0)], startPoint: .leading, endPoint: .trailing)
        } else if info.batteryLevel < 0.5 {
            return LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
        } else {
            return Theme.Gradients.battery
        }
    }
    
    private func thermalColor() -> Color {
        switch info.thermalState {
        case .nominal: return .green
        case .fair: return .yellow
        case .serious: return .orange
        case .critical: return .red
        @unknown default: return .green
        }
    }
    
    private func thermalStateText() -> String {
        switch info.thermalState {
        case .nominal: return "NOMINAL"
        case .fair: return "FAIR"
        case .serious: return "SERIOUS"
        case .critical: return "CRITICAL"
        @unknown default: return "NOMINAL"
        }
    }
    
    private func thermalDescription() -> String {
        switch info.thermalState {
        case .nominal: return "The device is cool. Performance is optimal."
        case .fair: return "The device is warm. Some micro-throttling might occur if running heavy loads."
        case .serious: return "The device is hot. Core performance and background syncs are being throttled."
        case .critical: return "The device is overheating. Critical CPU throttling active. Device needs to cool down."
        @unknown default: return "The device is operating within normal boundaries."
        }
    }
}
