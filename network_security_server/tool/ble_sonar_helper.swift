import Foundation
import CoreBluetooth

struct DiscoveredBLE: Codable {
    let id: String
    let name: String
    let rssi: Int
    let advCount: Int
    let companyId: Int?
    let appleContinuityType: Int?
    let isConnectable: Bool
}

struct ScanOutput: Codable {
    let status: String
    let devices: [DiscoveredBLE]
}

final class BLESonarScanner: NSObject, CBCentralManagerDelegate {
    private var centralManager: CBCentralManager!
    private var peripherals: [UUID: (name: String, rssi: Int, advCount: Int, companyId: Int?, appleType: Int?, connectable: Bool)] = [:]
    private let scanDurationSeconds: Double = 2.0
    private var didFinish = false

    override init() {
        super.init()
        let queue = DispatchQueue(label: "com.aetherglass.blesonar")
        self.centralManager = CBCentralManager(delegate: self, queue: queue, options: [CBCentralManagerOptionShowPowerAlertKey: false])

        // Hard safety timeout so the helper never hangs if Bluetooth state stalls
        DispatchQueue.global().asyncAfter(deadline: .now() + 3.2) { [weak self] in
            self?.finish(status: "timeout")
        }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            central.scanForPeripherals(
                withServices: nil,
                options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]
            )
            DispatchQueue.global().asyncAfter(deadline: .now() + scanDurationSeconds) { [weak self] in
                central.stopScan()
                self?.finish(status: "ok")
            }
        case .poweredOff:
            finish(status: "powered_off")
        case .unauthorized:
            finish(status: "unauthorized")
        case .unsupported:
            finish(status: "unsupported")
        default:
            break
        }
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let rssiVal = RSSI.intValue
        if rssiVal == 127 || rssiVal > 0 { return }

        let localName = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? peripheral.name
            ?? ""
        let connectable = (advertisementData[CBAdvertisementDataIsConnectable] as? NSNumber)?.boolValue ?? false

        var companyId: Int? = nil
        var appleType: Int? = nil
        if let mfgData = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data, mfgData.count >= 2 {
            let low = Int(mfgData[0])
            let high = Int(mfgData[1])
            companyId = low | (high << 8)
            if companyId == 0x004C && mfgData.count >= 3 {
                appleType = Int(mfgData[2])
            }
        }

        let uuid = peripheral.identifier
        if let existing = peripherals[uuid] {
            let bestName = existing.name.isEmpty ? localName : existing.name
            let bestRssi = max(existing.rssi, rssiVal)
            peripherals[uuid] = (
                name: bestName,
                rssi: bestRssi,
                advCount: existing.advCount + 1,
                companyId: existing.companyId ?? companyId,
                appleType: existing.appleType ?? appleType,
                connectable: existing.connectable || connectable
            )
        } else {
            peripherals[uuid] = (
                name: localName,
                rssi: rssiVal,
                advCount: 1,
                companyId: companyId,
                appleType: appleType,
                connectable: connectable
            )
        }
    }

    private func finish(status: String) {
        if didFinish { return }
        didFinish = true

        let list: [DiscoveredBLE] = peripherals.map { (uuid, info) in
            DiscoveredBLE(
                id: uuid.uuidString,
                name: info.name,
                rssi: info.rssi,
                advCount: info.advCount,
                companyId: info.companyId,
                appleContinuityType: info.appleType,
                isConnectable: info.connectable
            )
        }.sorted { $0.rssi > $1.rssi }

        let output = ScanOutput(status: status, devices: list)
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(output), let json = String(data: data, encoding: .utf8) {
            print(json)
        } else {
            print("{\"status\":\"encode_error\",\"devices\":[]}")
        }
        fflush(stdout)
        exit(0)
    }
}

let scanner = BLESonarScanner()
RunLoop.main.run()
