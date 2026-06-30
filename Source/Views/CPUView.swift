import SwiftUI

struct CPUView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Main Specs Card
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Image(systemName: "cpu")
                            .font(.largeTitle)
                            .foregroundColor(.cyan)
                            .glowing(color: .cyan, radius: 6)
                        
                        VStack(alignment: .leading) {
                            Text(info.specs.chipName)
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            Text("Processor details & core loads")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                        SpecRow(title: "Architecture", value: "ARM64 (Apple Silicon)")
                        SpecRow(title: "Process Node", value: info.specs.processSize)
                        SpecRow(title: "CPU Cores", value: info.specs.cpuCores)
                        SpecRow(title: "GPU Cores", value: info.specs.gpuCores)
                        SpecRow(title: "Physical Cores", value: "\(ProcessInfo.processInfo.processorCount)")
                        SpecRow(title: "Active Cores", value: "\(ProcessInfo.processInfo.activeProcessorCount)")
                    }
                }
                .glassCard(borderColor: .cyan.opacity(0.2))
                
                // CPU History Graph
                VStack(alignment: .leading, spacing: 15) {
                    Text("CPU Load History (Last 30s)")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    HistoryChart(data: info.cpuHistory, color: .cyan)
                        .frame(height: 150)
                    
                    HStack {
                        Text("Current Average:")
                            .foregroundColor(.gray)
                        Text(String(format: "%.1f%%", (info.cpuHistory.last ?? 0) * 100))
                            .bold()
                            .foregroundColor(.cyan)
                        Spacer()
                        Text("Min: \(String(format: "%.0f%%", (info.cpuHistory.min() ?? 0) * 100))")
                            .foregroundColor(.gray)
                        Text("|")
                            .foregroundColor(.white.opacity(0.1))
                        Text("Max: \(String(format: "%.0f%%", (info.cpuHistory.max() ?? 0) * 100))")
                            .foregroundColor(.gray)
                    }
                    .font(.caption)
                }
                .glassCard()
                
                // Per-Core Load Monitor
                VStack(alignment: .leading, spacing: 15) {
                    Text("Per-Core Utilization")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    if info.cpuUsage.isEmpty {
                        Text("Waiting for CPU metrics sample...")
                            .foregroundColor(.gray)
                            .font(.subheadline)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(0..<info.cpuUsage.count, id: \.self) { idx in
                                CoreRow(coreIndex: idx, load: info.cpuUsage[idx])
                            }
                        }
                    }
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
}

struct SpecRow: View {
    var title: String
    var value: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(value)
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(.white)
            }
            Spacer()
        }
    }
}

struct CoreRow: View {
    var coreIndex: Int
    var load: Double
    
    var body: some View {
        HStack {
            Text(String(format: "Core %02d", coreIndex + 1))
                .font(.system(.subheadline, design: .monospaced))
                .bold()
                .foregroundColor(.white)
                .frame(width: 70, alignment: .leading)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.05))
                        
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Theme.Gradients.cpu)
                        .frame(width: geo.size.width * CGFloat(load))
                        .glowing(color: .cyan, radius: load > 0.5 ? 2 : 0)
                }
            }
            .frame(height: 12)
            
            Text(String(format: "%5.1f%%", load * 100))
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(load > 0.8 ? .red : (load > 0.5 ? .yellow : .cyan))
                .bold()
                .frame(width: 65, alignment: .trailing)
        }
    }
}

struct HistoryChart: View {
    var data: [Double]
    var color: Color
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // Background Grid lines
                VStack(spacing: 0) {
                    Spacer()
                    Divider().background(Color.white.opacity(0.05))
                    Spacer()
                    Divider().background(Color.white.opacity(0.05))
                    Spacer()
                    Divider().background(Color.white.opacity(0.05))
                }
                
                // Area Fill
                Path { path in
                    guard data.count > 1 else { return }
                    
                    let width = geo.size.width
                    let height = geo.size.height
                    let stepX = width / CGFloat(data.count - 1)
                    
                    let minVal = 0.0
                    let maxVal = 1.0
                    
                    path.move(to: CGPoint(x: 0, y: height))
                    
                    for i in 0..<data.count {
                        let x = CGFloat(i) * stepX
                        let y = height - CGFloat((data[i] - minVal) / (maxVal - minVal)) * height
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                    
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(colors: [color.opacity(0.3), color.opacity(0.0)], startPoint: .top, endPoint: .bottom)
                )
                
                // Line
                Path { path in
                    guard data.count > 1 else { return }
                    
                    let width = geo.size.width
                    let height = geo.size.height
                    let stepX = width / CGFloat(data.count - 1)
                    
                    let minVal = 0.0
                    let maxVal = 1.0
                    
                    let startY = height - CGFloat((data[0] - minVal) / (maxVal - minVal)) * height
                    path.move(to: CGPoint(x: 0, y: startY))
                    
                    for i in 1..<data.count {
                        let x = CGFloat(i) * stepX
                        let y = height - CGFloat((data[i] - minVal) / (maxVal - minVal)) * height
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .glowing(color: color, radius: 4)
            }
        }
    }
}
