import SwiftUI

struct MemoryView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Main Ring and Breakdown Dashboard
                HStack(spacing: 20) {
                    // Circular Gauge
                    VStack {
                        let total = Double(info.totalMemory)
                        let used = Double(info.wiredMemory + info.activeMemory + info.compressedMemory)
                        let percent = total > 0 ? (used / total) : 0.0
                        let usedGB = used / (1024 * 1024 * 1024)
                        let totalGB = total / (1024 * 1024 * 1024)
                        
                        CircularProgressView(
                            progress: percent,
                            gradient: Theme.Gradients.memory,
                            lineWidth: 18,
                            label: String(format: "%.1f%%", percent * 100),
                            subLabel: "Used"
                        )
                        .frame(width: 160, height: 160)
                        
                        Text(String(format: "%.1f GB of %.1f GB Used", usedGB, totalGB))
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.white)
                            .bold()
                            .padding(.top, 10)
                    }
                    .frame(width: 200)
                    .glassCard(borderColor: .purple.opacity(0.2), glowColor: .purple, glowRadius: 2)
                    
                    // Quick stats list
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Memory Allocation")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        VStack(spacing: 8) {
                            MemoryCategoryRow(title: "Active", bytes: info.activeMemory, color: .purple, total: info.totalMemory)
                            MemoryCategoryRow(title: "Wired (System)", bytes: info.wiredMemory, color: .indigo, total: info.totalMemory)
                            MemoryCategoryRow(title: "Compressed", bytes: info.compressedMemory, color: .cyan, total: info.totalMemory)
                            MemoryCategoryRow(title: "Inactive (Cached)", bytes: info.inactiveMemory, color: .gray, total: info.totalMemory)
                            MemoryCategoryRow(title: "Free", bytes: info.freeMemory, color: .green, total: info.totalMemory)
                        }
                    }
                    .glassCard()
                }
                
                // RAM Usage History
                VStack(alignment: .leading, spacing: 15) {
                    Text("RAM Pressure History (Last 30s)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HistoryChart(data: info.ramHistory, color: .purple)
                        .frame(height: 150)
                    
                    HStack {
                        Text("Active Page Size:")
                            .foregroundColor(.gray)
                        Text("16 KB (Apple Silicon standard)")
                            .foregroundColor(.white)
                            .bold()
                        Spacer()
                        let freeGB = Double(info.freeMemory) / (1024 * 1024 * 1024)
                        Text(String(format: "Physical Free: %.2f GB", freeGB))
                            .bold()
                            .foregroundColor(.green)
                    }
                    .font(.caption)
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
}

struct MemoryCategoryRow: View {
    var title: String
    var bytes: UInt64
    var color: Color
    var total: UInt64
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.white)
            
            Spacer()
            
            let gb = Double(bytes) / (1024 * 1024 * 1024)
            Text(String(format: "%.2f GB", gb))
                .font(.system(.subheadline, design: .monospaced))
                .bold()
                .foregroundColor(.white)
            
            let percent = total > 0 ? (Double(bytes) / Double(total) * 100) : 0.0
            Text(String(format: "(%.1f%%)", percent))
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(.gray)
                .frame(width: 55, alignment: .trailing)
        }
    }
}
