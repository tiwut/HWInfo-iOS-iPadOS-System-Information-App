import SwiftUI

struct NetworkView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Real-time Throughput Card
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Image(systemName: "network")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                            .glowing(color: .blue, radius: 6)
                        
                        VStack(alignment: .leading) {
                            Text("Network Speed")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            Text("Real-time network bandwidth utilization")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        // Active Type
                        Text(info.networkType)
                            .font(.system(.headline, design: .rounded))
                            .bold()
                            .foregroundColor(.blue)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(20)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack(spacing: 20) {
                        // Download Speed
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Image(systemName: "arrow.down.circle.fill")
                                    .foregroundColor(.teal)
                                Text("Download Speed")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            Text(formatSpeed(info.downloadSpeed))
                                .font(.system(.title2, design: .monospaced))
                                .bold()
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Upload Speed
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Image(systemName: "arrow.up.circle.fill")
                                    .foregroundColor(.blue)
                                Text("Upload Speed")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            
                            Text(formatSpeed(info.uploadSpeed))
                                .font(.system(.title2, design: .monospaced))
                                .bold()
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .glassCard(borderColor: .blue.opacity(0.2))
                
                // IP & Interfaces
                VStack(alignment: .leading, spacing: 15) {
                    Text("Active Interfaces & IP Addresses")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if info.interfaces.isEmpty {
                        Text("No active interfaces found (offline)")
                            .foregroundColor(.gray)
                            .italic()
                            .font(.subheadline)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(info.interfaces) { interface in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Image(systemName: interface.type == .wifi ? "wifi" : (interface.type == .cellular ? "antenna.radiowaves.left.and.right" : "cable.connector"))
                                                .foregroundColor(.blue)
                                                .font(.caption)
                                            
                                            Text(interface.name)
                                                .font(.system(.subheadline, design: .monospaced))
                                                .bold()
                                                .foregroundColor(.white)
                                            
                                            Text(interface.family == .ipv4 ? "IPv4" : "IPv6")
                                                .font(.system(.caption2, design: .rounded))
                                                .foregroundColor(.gray)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.white.opacity(0.05))
                                                .cornerRadius(4)
                                        }
                                        
                                        Text(interface.ip)
                                            .font(.system(.body, design: .monospaced))
                                            .foregroundColor(.white)
                                            .bold()
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 10)
                                
                                if interface.id != info.interfaces.last?.id {
                                    Divider()
                                        .background(Color.white.opacity(0.05))
                                }
                            }
                        }
                    }
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
    
    private func formatSpeed(_ speedKB: Double) -> String {
        if speedKB > 1024 {
            return String(format: "%.2f MB/s", speedKB / 1024.0)
        } else {
            return String(format: "%.1f KB/s", speedKB)
        }
    }
}
