import Foundation
import UIKit
import MachO
import Network
import CoreMotion

enum NetworkInterfaceType {
    case wifi
    case cellular
    case other
}

enum IPFamily {
    case ipv4
    case ipv6
}

struct NetworkInterfaceInfo: Identifiable {
    let id = UUID()
    let name: String
    let ip: String
    let type: NetworkInterfaceType
    let family: IPFamily
}

struct DeviceModelSpecs {
    let marketingName: String
    let chipName: String
    let cpuCores: String
    let gpuCores: String
    let ramSize: String
    let processSize: String
}

class SystemInfoHelper: ObservableObject {
    
    // Timer for live stats
    private var timer: Timer?
    private let motionManager = CMMotionManager()
    private let altimeter = CMAltimeter()
    private let monitor = NWPathMonitor()
    
    // Device Info
    @Published var modelIdentifier: String = "Unknown"
    @Published var specs: DeviceModelSpecs = DeviceModelSpecs(marketingName: "iPad", chipName: "Apple Silicon", cpuCores: "Unknown", gpuCores: "Unknown", ramSize: "Unknown", processSize: "Unknown")
    @Published var osVersion: String = "iOS"
    @Published var deviceName: String = "Device"
    @Published var kernelVersion: String = ""
    @Published var bootTime: Date = Date()
    @Published var uptimeString: String = ""
    
    // CPU
    @Published var cpuUsage: [Double] = []
    @Published var cpuHistory: [Double] = Array(repeating: 0.0, count: 30)
    private var lastCpuTicks: [processor_cpu_load_info] = []
    
    // RAM
    @Published var totalMemory: UInt64 = 0
    @Published var freeMemory: UInt64 = 0
    @Published var activeMemory: UInt64 = 0
    @Published var inactiveMemory: UInt64 = 0
    @Published var wiredMemory: UInt64 = 0
    @Published var compressedMemory: UInt64 = 0
    @Published var ramHistory: [Double] = Array(repeating: 0.0, count: 30)
    
    // Storage
    @Published var totalDisk: Int64 = 0
    @Published var freeDisk: Int64 = 0
    @Published var usedDisk: Int64 = 0
    
    // Network
    @Published var networkType: String = "None"
    @Published var interfaces: [NetworkInterfaceInfo] = []
    @Published var downloadSpeed: Double = 0.0 // KB/s
    @Published var uploadSpeed: Double = 0.0   // KB/s
    private var lastNetIBytes: UInt64 = 0
    private var lastNetOBytes: UInt64 = 0
    private var lastNetTime: Date = Date()
    
    // Battery
    @Published var batteryLevel: Float = 0.0
    @Published var batteryState: UIDevice.BatteryState = .unknown
    @Published var isLowPowerMode: Bool = false
    @Published var thermalState: ProcessInfo.ThermalState = .nominal
    
    // Sensors
    @Published var screenResolution: String = ""
    @Published var screenScale: CGFloat = 1.0
    @Published var screenBrightness: Double = 0.0
    @Published var screenMaxRefreshRate: Int = 60
    
    @Published var accelX: Double = 0.0
    @Published var accelY: Double = 0.0
    @Published var accelZ: Double = 0.0
    @Published var gyroX: Double = 0.0
    @Published var gyroY: Double = 0.0
    @Published var gyroZ: Double = 0.0
    @Published var magX: Double = 0.0
    @Published var magY: Double = 0.0
    @Published var magZ: Double = 0.0
    @Published var pressure: Double = 0.0 // kPa
    @Published var relativeAltitude: Double = 0.0 // meters
    
    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        setupStaticInfo()
        setupNetworkMonitoring()
        startLiveUpdates()
    }
    
    deinit {
        stopLiveUpdates()
        monitor.cancel()
    }
    
    func startLiveUpdates() {
        updateDynamicInfo()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateDynamicInfo()
        }
        startSensors()
    }
    
    func stopLiveUpdates() {
        timer?.invalidate()
        timer = nil
        stopSensors()
    }
    
    private func setupStaticInfo() {
        // Model identifier e.g., iPad13,4
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        self.modelIdentifier = identifier
        self.specs = lookupSpecs(for: identifier)
        
        // System Details
        self.deviceName = UIDevice.current.name
        self.osVersion = "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
        self.totalMemory = ProcessInfo.processInfo.physicalMemory
        
        // Kernel version info
        var size = 0
        sysctlbyname("kern.version", nil, &size, nil, 0)
        var kernel = [CChar](repeating: 0, count: size)
        sysctlbyname("kern.version", &kernel, &size, nil, 0)
        let kernelRaw = String(cString: kernel)
        if let firstLine = kernelRaw.components(separatedBy: "\n").first {
            self.kernelVersion = firstLine
        } else {
            self.kernelVersion = kernelRaw
        }
        
        // Boot time
        var mib = [CTL_KERN, KERN_BOOTTIME]
        var bootTimeVal = timeval()
        var bootTimeSize = MemoryLayout<timeval>.size
        if sysctl(&mib, 2, &bootTimeVal, &bootTimeSize, nil, 0) == 0 {
            self.bootTime = Date(timeIntervalSince1970: TimeInterval(bootTimeVal.tv_sec) + TimeInterval(bootTimeVal.tv_usec) / 1000000.0)
        }
        
        // Screen Specs
        let bounds = UIScreen.main.bounds
        self.screenScale = UIScreen.main.scale
        self.screenResolution = "\(Int(bounds.width * screenScale)) x \(Int(bounds.height * screenScale))"
        self.screenMaxRefreshRate = UIScreen.main.maximumFramesPerSecond
    }
    
    private func setupNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                if path.usesInterfaceType(.wifi) {
                    self?.networkType = "Wi-Fi"
                } else if path.usesInterfaceType(.cellular) {
                    self?.networkType = "Cellular"
                } else if path.usesInterfaceType(.wiredEthernet) {
                    self?.networkType = "Ethernet"
                } else {
                    self?.networkType = "None"
                }
            }
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    private func updateDynamicInfo() {
        // System Uptime
        let uptime = ProcessInfo.processInfo.systemUptime
        let days = Int(uptime) / 86400
        let hours = (Int(uptime) % 86400) / 3600
        let minutes = (Int(uptime) % 3600) / 60
        let seconds = Int(uptime) % 60
        if days > 0 {
            self.uptimeString = "\(days)d \(hours)h \(minutes)m \(seconds)s"
        } else if hours > 0 {
            self.uptimeString = "\(hours)h \(minutes)m \(seconds)s"
        } else {
            self.uptimeString = "\(minutes)m \(seconds)s"
        }
        
        // Storage
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        if let path = paths.first {
            do {
                let attrs = try FileManager.default.attributesOfFileSystem(forPath: path)
                if let total = attrs[.systemSize] as? NSNumber,
                   let free = attrs[.systemFreeSize] as? NSNumber {
                    self.totalDisk = total.int64Value
                    self.freeDisk = free.int64Value
                    self.usedDisk = total.int64Value - free.int64Value
                }
            } catch {}
        }
        
        // Battery
        self.batteryLevel = UIDevice.current.batteryLevel
        self.batteryState = UIDevice.current.batteryState
        self.isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
        self.thermalState = ProcessInfo.processInfo.thermalState
        self.screenBrightness = Double(UIScreen.main.brightness)
        
        // RAM usage details
        updateRAMInfo()
        
        // CPU usage details
        updateCPUInfo()
        
        // Network throughput and IP listings
        updateNetworkInfo()
    }
    
    private func updateRAMInfo() {
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.size / MemoryLayout<integer_t>.size)
        var stats = vm_statistics64()
        
        let kerr = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            var pageSize: vm_size_t = 4096
            host_page_size(mach_host_self(), &pageSize)
            
            let wired = UInt64(stats.wire_count) * UInt64(pageSize)
            let active = UInt64(stats.active_count) * UInt64(pageSize)
            let inactive = UInt64(stats.inactive_count) * UInt64(pageSize)
            let compressed = UInt64(stats.compressor_page_count) * UInt64(pageSize)
            let free = UInt64(stats.free_count) * UInt64(pageSize)
            
            self.wiredMemory = wired
            self.activeMemory = active
            self.inactiveMemory = inactive
            self.compressedMemory = compressed
            self.freeMemory = free
            
            let usedRAM = Double(wired + active + compressed) / Double(totalMemory)
            self.ramHistory.removeFirst()
            self.ramHistory.append(usedRAM)
        }
    }
    
    private func updateCPUInfo() {
        var processorCount: natural_t = 0
        var processorInfo: processor_info_array_t?
        var processorInfoCount: mach_msg_type_number_t = 0
        
        let status = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &processorCount,
            &processorInfo,
            &processorInfoCount
        )
        
        if status == KERN_SUCCESS, let info = processorInfo {
            let cpuLoadInfo = info.withMemoryRebound(to: processor_cpu_load_info.self, capacity: Int(processorCount)) { ptr in
                Array(UnsafeBufferPointer(start: ptr, count: Int(processorCount)))
            }
            
            var usages: [Double] = []
            var averageUsage: Double = 0.0
            
            for i in 0..<Int(processorCount) {
                if i < lastCpuTicks.count {
                    let last = lastCpuTicks[i].cpu_ticks
                    let current = cpuLoadInfo[i].cpu_ticks
                    
                    let userDiff = Double(current.0 - last.0)
                    let sysDiff = Double(current.1 - last.1)
                    let idleDiff = Double(current.2 - last.2)
                    let niceDiff = Double(current.3 - last.3)
                    
                    let totalDiff = userDiff + sysDiff + idleDiff + niceDiff
                    
                    if totalDiff > 0 {
                        let activeDiff = userDiff + sysDiff + niceDiff
                        let coreUsage = activeDiff / totalDiff
                        usages.append(coreUsage)
                        averageUsage += coreUsage
                    } else {
                        usages.append(0.0)
                    }
                } else {
                    usages.append(0.0)
                }
            }
            
            if !usages.isEmpty {
                self.cpuUsage = usages
                let average = averageUsage / Double(usages.count)
                self.cpuHistory.removeFirst()
                self.cpuHistory.append(average)
            }
            
            self.lastCpuTicks = cpuLoadInfo
            
            // Deallocate memory allocated by host_processor_info
            let size = vm_size_t(processorInfoCount) * vm_size_t(MemoryLayout<integer_t>.size)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info), size)
        }
    }
    
    private func updateNetworkInfo() {
        // Retrieve interfaces
        var ipList = [NetworkInterfaceInfo]()
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0 else { return }
        defer { freeifaddrs(ifaddr) }
        
        var totalIBytes: UInt64 = 0
        var totalOBytes: UInt64 = 0
        
        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)
            let addrFamily = interface.ifa_addr.pointee.sa_family
            
            if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {
                var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                getnameinfo(interface.ifa_addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                            &hostname, socklen_t(hostname.count),
                            nil, socklen_t(0), NI_NUMERICHOST)
                let ip = String(cString: hostname)
                
                // Exclude loopback
                if name != "lo0" {
                    let type: NetworkInterfaceType = name.hasPrefix("en") ? .wifi : (name.hasPrefix("pdp_ip") ? .cellular : .other)
                    ipList.append(NetworkInterfaceInfo(name: name, ip: ip, type: type, family: addrFamily == UInt8(AF_INET) ? .ipv4 : .ipv6))
                }
            } else if addrFamily == UInt8(AF_LINK) {
                if let data = interface.ifa_data {
                    let ifData = data.assumingMemoryBound(to: if_data.self)
                    totalIBytes += UInt64(ifData.pointee.ifi_ibytes)
                    totalOBytes += UInt64(ifData.pointee.ifi_obytes)
                }
            }
        }
        
        self.interfaces = ipList
        
        // Calculate bandwidth speed
        let now = Date()
        let timeInterval = now.timeIntervalSince(lastNetTime)
        if timeInterval > 0 && lastNetIBytes > 0 && lastNetOBytes > 0 {
            if totalIBytes >= lastNetIBytes {
                let downloadDelta = Double(totalIBytes - lastNetIBytes)
                self.downloadSpeed = (downloadDelta / timeInterval) / 1024.0 // KB/s
            }
            if totalOBytes >= lastNetOBytes {
                let uploadDelta = Double(totalOBytes - lastNetOBytes)
                self.uploadSpeed = (uploadDelta / timeInterval) / 1024.0   // KB/s
            }
        }
        
        self.lastNetIBytes = totalIBytes
        self.lastNetOBytes = totalOBytes
        self.lastNetTime = now
    }
    
    private func startSensors() {
        if motionManager.isAccelerometerAvailable {
            motionManager.accelerometerUpdateInterval = 0.2
            motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
                if let data = data {
                    self?.accelX = data.acceleration.x
                    self?.accelY = data.acceleration.y
                    self?.accelZ = data.acceleration.z
                }
            }
        }
        if motionManager.isGyroAvailable {
            motionManager.gyroUpdateInterval = 0.2
            motionManager.startGyroUpdates(to: .main) { [weak self] data, _ in
                if let data = data {
                    self?.gyroX = data.rotationRate.x
                    self?.gyroY = data.rotationRate.y
                    self?.gyroZ = data.rotationRate.z
                }
            }
        }
        if motionManager.isMagnetometerAvailable {
            motionManager.magnetometerUpdateInterval = 0.2
            motionManager.startMagnetometerUpdates(to: .main) { [weak self] data, _ in
                if let data = data {
                    self?.magX = data.magneticField.x
                    self?.magY = data.magneticField.y
                    self?.magZ = data.magneticField.z
                }
            }
        }
        if CMAltimeter.isRelativeAltitudeAvailable() {
            altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in
                if let data = data {
                    self?.pressure = data.pressure.doubleValue * 10.0 // convert kPa to hPa
                    self?.relativeAltitude = data.relativeAltitude.doubleValue
                }
            }
        }
    }
    
    private func stopSensors() {
        motionManager.stopAccelerometerUpdates()
        motionManager.stopGyroUpdates()
        motionManager.stopMagnetometerUpdates()
        altimeter.stopRelativeAltitudeUpdates()
    }
    
    private func lookupSpecs(for machine: String) -> DeviceModelSpecs {
        let database: [String: DeviceModelSpecs] = [
            // Simulators
            "x86_64": DeviceModelSpecs(marketingName: "iPad Simulator (Intel)", chipName: "macOS Host CPU", cpuCores: "Host Cores", gpuCores: "Host Cores", ramSize: "Host RAM", processSize: "Host Process"),
            "arm64": DeviceModelSpecs(marketingName: "iPad Simulator (Apple Silicon)", chipName: "macOS Host CPU", cpuCores: "Host Cores", gpuCores: "Host Cores", ramSize: "Host RAM", processSize: "Host Process"),
            
            // iPad Pro M4 (2024)
            "iPad16,3": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (M4)", chipName: "Apple M4", cpuCores: "9 or 10 Cores (3/4P + 6E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "3nm (TSMC N3E)"),
            "iPad16,4": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (M4, Cellular)", chipName: "Apple M4", cpuCores: "9 or 10 Cores (3/4P + 6E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "3nm (TSMC N3E)"),
            "iPad16,5": DeviceModelSpecs(marketingName: "iPad Pro 13-inch (M4)", chipName: "Apple M4", cpuCores: "9 or 10 Cores (3/4P + 6E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "3nm (TSMC N3E)"),
            "iPad16,6": DeviceModelSpecs(marketingName: "iPad Pro 13-inch (M4, Cellular)", chipName: "Apple M4", cpuCores: "9 or 10 Cores (3/4P + 6E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "3nm (TSMC N3E)"),
            
            // iPad Air M2 (2024)
            "iPad14,8": DeviceModelSpecs(marketingName: "iPad Air 11-inch (M2)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,9": DeviceModelSpecs(marketingName: "iPad Air 11-inch (M2, Cellular)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,10": DeviceModelSpecs(marketingName: "iPad Air 13-inch (M2)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,11": DeviceModelSpecs(marketingName: "iPad Air 13-inch (M2, Cellular)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5P)"),
            
            // iPad Pro M2 (2022)
            "iPad14,3": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (4th Gen)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,4": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (4th Gen, Cellular)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,5": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (6th Gen)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5P)"),
            "iPad14,6": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (6th Gen, Cellular)", chipName: "Apple M2", cpuCores: "8-Core (4P + 4E)", gpuCores: "10-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5P)"),

            // iPad Pro M1 (2021)
            "iPad13,4": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (3rd Gen)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,5": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (3rd Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,6": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (3rd Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,7": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (3rd Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,8": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (5th Gen)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,9": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (5th Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,10": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (5th Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),
            "iPad13,11": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (5th Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB or 16GB", processSize: "5nm (TSMC N5)"),

            // iPad Air 5 (2022)
            "iPad13,16": DeviceModelSpecs(marketingName: "iPad Air (5th Gen)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5)"),
            "iPad13,17": DeviceModelSpecs(marketingName: "iPad Air (5th Gen, Cellular)", chipName: "Apple M1", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "8GB", processSize: "5nm (TSMC N5)"),

            // iPad Air 4 (2020)
            "iPad13,1": DeviceModelSpecs(marketingName: "iPad Air (4th Gen)", chipName: "Apple A14 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),
            "iPad13,2": DeviceModelSpecs(marketingName: "iPad Air (4th Gen, Cellular)", chipName: "Apple A14 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),

            // iPad mini A17 Pro (2024)
            "iPad16,1": DeviceModelSpecs(marketingName: "iPad mini (A17 Pro)", chipName: "Apple A17 Pro", cpuCores: "6-Core (2P + 4E)", gpuCores: "5-Core Apple GPU", ramSize: "8GB", processSize: "3nm (TSMC N3B)"),
            "iPad16,2": DeviceModelSpecs(marketingName: "iPad mini (A17 Pro, Cellular)", chipName: "Apple A17 Pro", cpuCores: "6-Core (2P + 4E)", gpuCores: "5-Core Apple GPU", ramSize: "8GB", processSize: "3nm (TSMC N3B)"),

            // iPad mini 6 (2021)
            "iPad14,1": DeviceModelSpecs(marketingName: "iPad mini (6th Gen)", chipName: "Apple A15 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "5-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),
            "iPad14,2": DeviceModelSpecs(marketingName: "iPad mini (6th Gen, Cellular)", chipName: "Apple A15 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "5-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),

            // iPad 10th Gen (2022)
            "iPad13,18": DeviceModelSpecs(marketingName: "iPad (10th Gen)", chipName: "Apple A14 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),
            "iPad13,19": DeviceModelSpecs(marketingName: "iPad (10th Gen, Cellular)", chipName: "Apple A14 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "4GB", processSize: "5nm (TSMC N5)"),

            // iPad 9th Gen (2021)
            "iPad12,1": DeviceModelSpecs(marketingName: "iPad (9th Gen)", chipName: "Apple A13 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "3GB", processSize: "7nm (TSMC N7P)"),
            "iPad12,2": DeviceModelSpecs(marketingName: "iPad (9th Gen, Cellular)", chipName: "Apple A13 Bionic", cpuCores: "6-Core (2P + 4E)", gpuCores: "4-Core Apple GPU", ramSize: "3GB", processSize: "7nm (TSMC N7P)"),

            // iPad Pro 2020 (A12Z)
            "iPad8,9": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (2nd Gen)", chipName: "Apple A12Z Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,10": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (2nd Gen, Cellular)", chipName: "Apple A12Z Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,11": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (4th Gen)", chipName: "Apple A12Z Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,12": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (4th Gen, Cellular)", chipName: "Apple A12Z Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "8-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),

            // iPad Pro 2018 (A12X)
            "iPad8,1": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (1st Gen)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "4GB or 6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,2": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (1st Gen, 1TB)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,3": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (1st Gen, Cellular)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "4GB or 6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,4": DeviceModelSpecs(marketingName: "iPad Pro 11-inch (1st Gen, Cellular, 1TB)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,5": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (3rd Gen)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "4GB or 6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,6": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (3rd Gen, 1TB)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,7": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (3rd Gen, Cellular)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "4GB or 6GB", processSize: "7nm (TSMC N7)"),
            "iPad8,8": DeviceModelSpecs(marketingName: "iPad Pro 12.9-inch (3rd Gen, Cellular, 1TB)", chipName: "Apple A12X Bionic", cpuCores: "8-Core (4P + 4E)", gpuCores: "7-Core Apple GPU", ramSize: "6GB", processSize: "7nm (TSMC N7)")
        ]
        
        // Fallback for newer models or models not listed (like iPhones running universal app)
        if let specs = database[machine] {
            return specs
        }
        
        if machine.hasPrefix("iPhone15,") {
            return DeviceModelSpecs(marketingName: "iPhone 14 Pro / Pro Max", chipName: "Apple A16 Bionic", cpuCores: "6-Core", gpuCores: "5-Core GPU", ramSize: "6GB", processSize: "4nm")
        } else if machine.hasPrefix("iPhone16,") {
            return DeviceModelSpecs(marketingName: "iPhone 15 Pro / Pro Max", chipName: "Apple A17 Pro", cpuCores: "6-Core", gpuCores: "6-Core GPU", ramSize: "8GB", processSize: "3nm")
        } else if machine.hasPrefix("iPhone17,") {
            return DeviceModelSpecs(marketingName: "iPhone 16 / 16 Pro", chipName: "Apple A18 / A18 Pro", cpuCores: "6-Core", gpuCores: "5 or 6-Core GPU", ramSize: "8GB", processSize: "3nm")
        }
        
        // Generic fallback
        return DeviceModelSpecs(
            marketingName: "iPad (\(machine))",
            chipName: "Apple Silicon",
            cpuCores: "\(ProcessInfo.processInfo.processorCount) Cores",
            gpuCores: "Apple GPU",
            ramSize: "\(Double(ProcessInfo.processInfo.physicalMemory) / (1024*1024*1024) == 6 ? 6 : (Double(ProcessInfo.processInfo.physicalMemory) / (1024*1024*1024) > 8 ? 16 : 8))GB",
            processSize: "TSMC FinFET"
        )
    }
}
