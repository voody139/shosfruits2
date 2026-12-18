import Foundation
import UIKit

enum DeviceInfoService {
    static func currentDeviceInfo() -> DeviceInfo {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let device = UIDevice.current
        let process = ProcessInfo.processInfo

        return DeviceInfo(
            modelIdentifier: modelIdentifier(),
            systemName: device.systemName,
            systemVersion: device.systemVersion,
            name: device.name,
            processorCount: process.processorCount,
            physicalMemoryBytes: process.physicalMemory,
            batteryLevel: device.batteryLevel,
            batteryState: batteryStateDescription(device.batteryState)
        )
    }

    private static func modelIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce(into: "") { partialResult, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            partialResult.append(Character(UnicodeScalar(UInt8(value))))
        }
        return identifier.isEmpty ? "Unknown" : identifier
    }

    private static func batteryStateDescription(_ state: UIDevice.BatteryState) -> String {
        switch state {
        case .charging: return "Charging"
        case .full: return "Full"
        case .unplugged: return "Unplugged"
        case .unknown: return "Unknown"
        @unknown default: return "Unknown"
        }
    }
}
