import SwiftUI

struct MainScreen<VM: ViewModelLogic>: View {
    @StateObject var viewModel: VM
    
    @State private var bluetoothStatus = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var selectedDevice: BluetoothDevice?
    
    init(viewModel: VM) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    Toggle(isOn: $bluetoothStatus) {
                        Text("Bluetooth")
                    }
                    .padding(.horizontal)
                    .onChange(of: bluetoothStatus) { oldValue, newValue in
                        if newValue {
                            viewModel.turnOnBluetooth()
                        } else {
                            viewModel.turnOffBluetooth()
                        }
                    }
                    
                    Button {
                        viewModel.printCoreData()
                    } label: {
                        Text("History")
                    }
                }
                .padding(.horizontal)
                
                if viewModel.isScanning {
                    VStack(spacing: 4) {
                        ProgressView(value: viewModel.scanProgress) {
                            Text("Сканирование...")
                        }
                        .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                        .padding(.horizontal)
                        
                        Text("Осталось: \(Int((1 - viewModel.scanProgress) * viewModel.scanTimeout)) сек")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 12)
                }
                
                List {
                    ForEach(viewModel.discoveredDevices) { device in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(device.name ?? "Unknown")
                                    .font(.headline)
                                Text(device.uuid)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedDevice = device
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("\(device.rssi) dBm")
                                    .font(.caption)
                                    .foregroundColor(signalColor(device.rssi))
                                
                                Button {
                                    if device.status == .disconnected {
                                        viewModel.connectToDevice(uuid: device.uuid)
                                    } else if device.status == .connected {
                                        viewModel.disconnectDevice(uuid: device.uuid)
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: statusIcon(for: device.status))
                                        Text(statusButtonText(for: device.status))
                                            .font(.caption)
                                    }
                                    .padding(6)
                                    .background(statusColor(device.status).opacity(0.2))
                                    .foregroundColor(statusColor(device.status))
                                    .cornerRadius(8)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .disabled(device.status == .connecting || device.status == .disconnecting)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(PlainListStyle())
                .refreshable {
                    guard bluetoothStatus else { return }
                    viewModel.refreshScan()
                }
                .onAppear {
                    UITableView.appearance().separatorStyle = .none
                    UITableView.appearance().backgroundColor = .clear
                }
            }
            .navigationTitle("Bluetooth Сканер")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedDevice) { device in
                BluetoothDeviceDetailView(device: device)
            }
            .alert("Bluetooth", isPresented: $showAlert) {
                Button("OK") { }
            } message: {
                Text(alertMessage)
            }
            .onChange(of: viewModel.error) { _, error in
                if let error = error {
                    alertMessage = error
                    showAlert = true
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private func signalColor(_ rssi: Int) -> Color {
        rssi >= -50 ? .green : (rssi >= -70 ? .yellow : .red)
    }
    
    private func statusColor(_ status: BluetoothDevice.ConnectionStatus) -> Color {
        switch status {
        case .connected:     return .green
        case .connecting:    return .orange
        case .disconnecting: return .orange
        case .disconnected:  return .gray
        }
    }
    
    private func statusButtonText(for status: BluetoothDevice.ConnectionStatus) -> String {
        switch status {
        case .disconnected:  return "Connect"
        case .connecting:    return "Connecting..."
        case .connected:     return "Disconnect"
        case .disconnecting: return "Disconnecting..."
        }
    }

    private func statusIcon(for status: BluetoothDevice.ConnectionStatus) -> String {
        switch status {
        case .disconnected:  return "bolt.slash"
        case .connecting:    return "bolt"
        case .connected:     return "bolt.fill"
        case .disconnecting: return "bolt.slash"
        }
    }
}

struct BluetoothDeviceDetailView: View {
    let device: BluetoothDevice
    
    var body: some View {
        Form {
            Section("Информация") {
                LabeledContent("Имя", value: device.name ?? "Неизвестно")
                LabeledContent("UUID", value: device.uuid)
                LabeledContent("RSSI", value: "\(device.rssi) dBm")
                LabeledContent("Статус", value: device.status.rawValue)
                LabeledContent("Обнаружено", value: device.discoveredAt, format: .dateTime)
            }
        }
        .navigationTitle("Детали")
    }
}
