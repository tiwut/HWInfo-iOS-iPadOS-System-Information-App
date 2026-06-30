import SwiftUI

struct StorageView: View {
    @ObservedObject var info: SystemInfoHelper
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Main Storage Card
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Image(systemName: "internaldrive")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                            .glowing(color: .orange, radius: 6)
                        
                        VStack(alignment: .leading) {
                            Text("Disk Capacity")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                            Text("Onboard Flash Storage details")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    let total = Double(info.totalDisk)
                    let used = Double(info.usedDisk)
                    let percent = total > 0 ? (used / total) : 0.0
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Used Space")
                                .font(.caption)
                                .foregroundColor(.gray)
                            let usedGB = used / (1024 * 1024 * 1024)
                            Text(String(format: "%.1f GB", usedGB))
                                .font(.title)
                                .bold()
                                .foregroundColor(.white)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 5) {
                            Text("Free Space")
                                .font(.caption)
                                .foregroundColor(.gray)
                            let freeGB = Double(info.freeDisk) / (1024 * 1024 * 1024)
                            Text(String(format: "%.1f GB", freeGB))
                                .font(.title)
                                .bold()
                                .foregroundColor(.orange)
                        }
                    }
                    
                    // Progress Bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.white.opacity(0.05))
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Theme.Gradients.storage)
                                .frame(width: geo.size.width * CGFloat(percent))
                                .glowing(color: .orange, radius: 2)
                        }
                    }
                    .frame(height: 16)
                    .padding(.vertical, 5)
                    
                    HStack {
                        Text(String(format: "%.1f%% of storage occupied", percent * 100))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Spacer()
                        let totalGB = total / (1024 * 1024 * 1024)
                        Text(String(format: "Total Capability: %.0f GB", totalGB))
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .bold()
                    }
                }
                .glassCard(borderColor: .orange.opacity(0.2))
                
                // Mount Info
                VStack(alignment: .leading, spacing: 15) {
                    Text("File System Properties")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    VStack(spacing: 12) {
                        FileSystemRow(title: "Main Directory Mount", value: NSHomeDirectory())
                        FileSystemRow(title: "File System Type", value: "APFS (Apple File System)")
                        FileSystemRow(title: "Disk Format", value: "Encrypted (Standard iOS File Protection)")
                        FileSystemRow(title: "Temporary Directory", value: NSTemporaryDirectory())
                    }
                }
                .glassCard()
            }
            .padding(.bottom, 30)
        }
    }
}

struct FileSystemRow: View {
    var title: String
    var value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(.white)
                .bold()
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
