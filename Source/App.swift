import SwiftUI

@main
struct HWInfoApp: App {
    var body: some Scene {
        WindowGroup {
            MainAppView()
                .preferredColorScheme(.dark)
        }
    }
}

struct MainAppView: View {
    @StateObject private var info = SystemInfoHelper()
    @State private var selectedTab: String = "Dashboard"
    
    var body: some View {
        NavigationSplitView {
            List {
                Section(header: Text("Overview").foregroundColor(.gray)) {
                    SidebarRow(
                        title: "Dashboard",
                        icon: "square.grid.2x2.fill",
                        color: .indigo,
                        isSelected: selectedTab == "Dashboard"
                    ) {
                        selectedTab = "Dashboard"
                    }
                }
                
                Section(header: Text("Hardware").foregroundColor(.gray)) {
                    SidebarRow(
                        title: "CPU & SoC",
                        icon: "cpu",
                        color: .cyan,
                        isSelected: selectedTab == "CPU"
                    ) {
                        selectedTab = "CPU"
                    }
                    
                    SidebarRow(
                        title: "Memory (RAM)",
                        icon: "memorychip",
                        color: .purple,
                        isSelected: selectedTab == "Memory"
                    ) {
                        selectedTab = "Memory"
                    }
                    
                    SidebarRow(
                        title: "Storage",
                        icon: "internaldrive",
                        color: .orange,
                        isSelected: selectedTab == "Storage"
                    ) {
                        selectedTab = "Storage"
                    }
                }
                
                Section(header: Text("System & Network").foregroundColor(.gray)) {
                    SidebarRow(
                        title: "Network Status",
                        icon: "wifi",
                        color: .blue,
                        isSelected: selectedTab == "Network"
                    ) {
                        selectedTab = "Network"
                    }
                    
                    SidebarRow(
                        title: "Power & Thermals",
                        icon: "battery.100",
                        color: .green,
                        isSelected: selectedTab == "Power"
                    ) {
                        selectedTab = "Power"
                    }
                    
                    SidebarRow(
                        title: "Sensors & Display",
                        icon: "gyroscope",
                        color: .red,
                        isSelected: selectedTab == "Sensors"
                    ) {
                        selectedTab = "Sensors"
                    }
                }
            }
            .listStyle(SidebarListStyle())
            .navigationTitle("HWInfo")
            
        } detail: {
            ZStack {
                Theme.backgroundColor
                    .ignoresSafeArea()
                
                Group {
                    switch selectedTab {
                    case "Dashboard":
                        DashboardView(info: info, selectedTab: $selectedTab)
                    case "CPU":
                        CPUView(info: info)
                    case "Memory":
                        MemoryView(info: info)
                    case "Storage":
                        StorageView(info: info)
                    case "Network":
                        NetworkView(info: info)
                    case "Power":
                        BatteryView(info: info)
                    case "Sensors":
                        SensorsView(info: info)
                    default:
                        DashboardView(info: info, selectedTab: $selectedTab)
                    }
                }
                .navigationTitle(selectedTab)
                .navigationBarTitleDisplayMode(.inline)
                .padding(.horizontal, 24)
                .padding(.top, 10)
            }
        }
    }
}

struct SidebarRow: View {
    var title: String
    var icon: String
    var color: Color
    var isSelected: Bool
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Label {
                    Text(title)
                        .font(.system(.body, design: .rounded))
                        .bold()
                        .foregroundColor(isSelected ? .white : .primary)
                } icon: {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.body)
                }
                Spacer()
                if isSelected {
                    Circle()
                        .fill(color)
                        .frame(width: 6, height: 6)
                        .glowing(color: color, radius: 2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .listRowBackground(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? color.opacity(0.12) : Color.clear)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
        )
    }
}
