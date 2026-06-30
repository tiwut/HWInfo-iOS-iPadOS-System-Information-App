import SwiftUI

struct DashboardView: View {
    @ObservedObject var info: SystemInfoHelper
    @Binding var selectedTab: String
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Top Header Card
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(info.specs.marketingName)
                            .font(.system(.title, design: .rounded))
                            .bold()
                            .foregroundColor(.white)
                        
                        Text("\(info.specs.chipName) • \(info.modelIdentifier) • \(info.osVersion)")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(Theme.secondaryTextColor)
                    }
                    Spacer()
                    
                    // Live Status Indicator
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                            .glowing(color: .green)
                        Text("Live Polling")
                            .font(.system(.caption, design: .rounded))
                            .bold()
                            .foregroundColor(.green)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(20)
                }
                .glassCard(borderColor: .cyan.opacity(0.3), glowColor: .cyan, glowRadius: 4)
                
                // Dashboard Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    
                    // CPU Card
                    Button(action: { selectedTab = "CPU" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "cpu")
                                    .font(.title2)
                                    .foregroundColor(.cyan)
                                Text("CPU")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack(alignment: .bottom) {
                                let avgCPU = info.cpuHistory.last ?? 0.0
                                Text(String(format: "%.1f%%", avgCPU * 100))
                                    .font(.system(.largeTitle, design: .rounded))
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Sparkline(data: info.cpuHistory, color: .cyan)
                                    .frame(width: 100, height: 35)
                            }
                            
                            ProgressView(value: info.cpuHistory.last ?? 0.0, total: 1.0)
                                .accentColor(.cyan)
                                .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            
                            Text("\(info.cpuUsage.count) Cores Active")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .glassCard(borderColor: .cyan.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // RAM Card
                    Button(action: { selectedTab = "Memory" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "memorychip")
                                    .font(.title2)
                                    .foregroundColor(.purple)
                                Text("Memory")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack(alignment: .bottom) {
                                let total = Double(info.totalMemory)
                                let used = Double(info.wiredMemory + info.activeMemory + info.compressedMemory)
                                let percent = total > 0 ? (used / total) : 0.0
                                
                                Text(String(format: "%.1f%%", percent * 100))
                                    .font(.system(.largeTitle, design: .rounded))
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Sparkline(data: info.ramHistory, color: .purple)
                                    .frame(width: 100, height: 35)
                            }
                            
                            let total = Double(info.totalMemory)
                            let used = Double(info.wiredMemory + info.activeMemory + info.compressedMemory)
                            ProgressView(value: total > 0 ? used : 0, total: total > 0 ? total : 1)
                                .accentColor(.purple)
                                .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            
                            let usedGB = used / (1024 * 1024 * 1024)
                            let totalGB = total / (1024 * 1024 * 1024)
                            Text(String(format: "Using %.1f GB of %.0f GB", usedGB, totalGB))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .glassCard(borderColor: .purple.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Storage Card
                    Button(action: { selectedTab = "Storage" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "internaldrive")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                                Text("Storage")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            let total = Double(info.totalDisk)
                            let used = Double(info.usedDisk)
                            let percent = total > 0 ? (used / total) : 0.0
                            
                            HStack(alignment: .bottom) {
                                Text(String(format: "%.1f%%", percent * 100))
                                    .font(.system(.largeTitle, design: .rounded))
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                let freeGB = Double(info.freeDisk) / (1024 * 1024 * 1024)
                                Text(String(format: "%.1f GB Free", freeGB))
                                    .font(.system(.headline, design: .rounded))
                                    .foregroundColor(.orange)
                            }
                            
                            ProgressView(value: used, total: total > 0 ? total : 1)
                                .accentColor(.orange)
                                .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            
                            let totalGB = total / (1024 * 1024 * 1024)
                            let usedGB = used / (1024 * 1024 * 1024)
                            Text(String(format: "Used %.1f GB of %.1f GB", usedGB, totalGB))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .glassCard(borderColor: .orange.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Battery Card
                    Button(action: { selectedTab = "Power" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: info.batteryState == .charging ? "battery.100.bolt" : "battery.100")
                                    .font(.title2)
                                    .foregroundColor(.green)
                                Text("Battery")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack(alignment: .bottom) {
                                Text(info.batteryLevel >= 0 ? String(format: "%.0f%%", info.batteryLevel * 100) : "N/A")
                                    .font(.system(.largeTitle, design: .rounded))
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text(batteryStateText())
                                    .font(.headline)
                                    .bold()
                                    .foregroundColor(info.batteryState == .charging ? .green : .gray)
                            }
                            
                            ProgressView(value: info.batteryLevel >= 0 ? Double(info.batteryLevel) : 0, total: 1.0)
                                .accentColor(.green)
                                .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            
                            Text(info.isLowPowerMode ? "Low Power Mode Enabled" : "Normal Power Mode")
                                .font(.caption)
                                .foregroundColor(info.isLowPowerMode ? .yellow : .gray)
                        }
                        .glassCard(borderColor: .green.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Network Card
                    Button(action: { selectedTab = "Network" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "wifi")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                                Text("Network")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Image(systemName: "arrow.down")
                                            .foregroundColor(.teal)
                                            .font(.caption)
                                        Text(formatSpeed(info.downloadSpeed))
                                            .font(.system(.body, design: .monospaced))
                                            .foregroundColor(.white)
                                            .bold()
                                    }
                                    HStack {
                                        Image(systemName: "arrow.up")
                                            .foregroundColor(.blue)
                                            .font(.caption)
                                        Text(formatSpeed(info.uploadSpeed))
                                            .font(.system(.body, design: .monospaced))
                                            .foregroundColor(.white)
                                            .bold()
                                    }
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 5) {
                                    Text("Type: \(info.networkType)")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                    
                                    if let primaryIP = info.interfaces.first(where: { $0.family == .ipv4 })?.ip {
                                        Text(primaryIP)
                                            .font(.system(.caption2, design: .monospaced))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .frame(height: 70)
                        }
                        .glassCard(borderColor: .blue.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Sensors Card
                    Button(action: { selectedTab = "Sensors" }) {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "gyroscope")
                                    .font(.title2)
                                    .foregroundColor(.red)
                                Text("Sensors & Screen")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text("Refresh:")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                        Text("\(info.screenMaxRefreshRate)Hz")
                                            .font(.caption)
                                            .bold()
                                            .foregroundColor(.white)
                                    }
                                    HStack {
                                        Text("Bright:")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                        Text(String(format: "%.0f%%", info.screenBrightness * 100))
                                            .font(.caption)
                                            .bold()
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 6) {
                                    HStack {
                                        Text("Accel:")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                        Text(String(format: "%.2fG", abs(info.accelX) + abs(info.accelY) + abs(info.accelZ)))
                                            .font(.caption)
                                            .bold()
                                            .foregroundColor(.red)
                                    }
                                    HStack {
                                        Text("Baro:")
                                            .foregroundColor(.gray)
                                            .font(.caption)
                                        Text(info.pressure > 0 ? String(format: "%.1fhPa", info.pressure) : "N/A")
                                            .font(.caption)
                                            .bold()
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                            .frame(height: 70)
                        }
                        .glassCard(borderColor: .red.opacity(0.1))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                // System Uptime Card
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.indigo)
                    Text("System Uptime:")
                        .foregroundColor(.gray)
                    Text(info.uptimeString)
                        .font(.system(.body, design: .rounded))
                        .bold()
                        .foregroundColor(.white)
                    Spacer()
                    Text("Boot:")
                        .foregroundColor(.gray)
                    Text(formatDate(info.bootTime))
                        .font(.caption)
                        .foregroundColor(.white)
                }
                .glassCard(borderColor: .indigo.opacity(0.1))
            }
            .padding(.bottom, 30)
        }
    }
    
    private func batteryStateText() -> String {
        switch info.batteryState {
        case .unplugged: return "Unplugged"
        case .charging: return "Charging"
        case .full: return "Full"
        case .unknown: return "Unknown"
        @unknown default: return "Unknown"
        }
    }
    
    private func formatSpeed(_ speedKB: Double) -> String {
        if speedKB > 1024 {
            return String(format: "%.2f MB/s", speedKB / 1024.0)
        } else {
            return String(format: "%.1f KB/s", speedKB)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}

struct Sparkline: View {
    var data: [Double]
    var color: Color
    
    var body: some View {
        GeometryReader { geo in
            Path { path in
                guard data.count > 1 else { return }
                
                let width = geo.size.width
                let height = geo.size.height
                let stepX = width / CGFloat(data.count - 1)
                
                let minVal = data.min() ?? 0.0
                let maxVal = data.max() ?? 1.0
                let delta = maxVal - minVal > 0 ? (maxVal - minVal) : 1.0
                
                let startY = height - CGFloat((data[0] - minVal) / delta) * height
                path.move(to: CGPoint(x: 0, y: startY))
                
                for i in 1..<data.count {
                    let x = CGFloat(i) * stepX
                    let y = height - CGFloat((data[i] - minVal) / delta) * height
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            .glowing(color: color, radius: 4)
        }
    }
}
