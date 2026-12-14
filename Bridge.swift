import UIKit
import CoreBluetooth

@main class App: UIResponder, UIApplicationDelegate {
 var window: UIWindow?
 func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
  window = UIWindow(frame: UIScreen.main.bounds); window?.rootViewController = Bridge(); window?.makeKeyAndVisible(); application.isIdleTimerDisabled = true; return true
 }
}
class Bridge: UIViewController, CBPeripheralManagerDelegate {
 let serviceID = CBUUID(string: "C01A0001-9D44-4C89-AB12-123456789ABC")
 let charID = CBUUID(string: "C01A0002-9D44-4C89-AB12-123456789ABC")
 var manager: CBPeripheralManager!
 var characteristic: CBMutableCharacteristic!
 let status = UILabel()
 override var canBecomeFirstResponder: Bool { true }
 override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); becomeFirstResponder() }
 override func viewDidLoad() {
  super.viewDidLoad(); view.backgroundColor = .systemBackground
  let stack = UIStackView(); stack.axis = .vertical; stack.spacing = 24; stack.translatesAutoresizingMaskIntoConstraints = false
  status.text = "Starting Bluetooth"; status.numberOfLines = 0; stack.addArrangedSubview(status)
  for (title, action) in [("Previous", #selector(previous)), ("Next", #selector(next)), ("Black screen", #selector(black))] { let b = UIButton(type: .system); b.setTitle(title, for: .normal); b.addTarget(self, action: action, for: .touchUpInside); stack.addArrangedSubview(b) }
  view.addSubview(stack); NSLayoutConstraint.activate([stack.centerYAnchor.constraint(equalTo: view.centerYAnchor), stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 30), stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -30)])
  manager = CBPeripheralManager(delegate: self, queue: nil)
 }
 override var keyCommands: [UIKeyCommand]? { [(UIKeyCommand.inputLeftArrow, #selector(previous)), (UIKeyCommand.inputRightArrow, #selector(next)), ("b", #selector(black))].map { let k = UIKeyCommand(input: $0.0, modifierFlags: [], action: $0.1); k.wantsPriorityOverSystemBehavior = true; return k } }
 @objc func previous() { send(2) }; @objc func next() { send(1) }; @objc func black() { send(3) }
 func send(_ value: UInt8) { guard manager.state == .poweredOn, let c = characteristic, !(c.subscribedCentrals ?? []).isEmpty else { status.text = "No Windows subscriber"; return }; let ok = manager.updateValue(Data([value]), for: c, onSubscribedCentrals: nil); status.text = ok ? "Sent command \(value)" : "Bluetooth busy; retry" }
 func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) { guard peripheral.state == .poweredOn else { status.text = "Bluetooth unavailable: \(peripheral.state.rawValue)"; return }; peripheral.removeAllServices(); characteristic = CBMutableCharacteristic(type: charID, properties: [.notify], value: nil, permissions: []); let service = CBMutableService(type: serviceID, primary: true); service.characteristics = [characteristic]; peripheral.add(service) }
 func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) { if let error = error { status.text = error.localizedDescription; return }; peripheral.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [serviceID], CBAdvertisementDataLocalNameKey: "Satechi Bridge"]) }
 func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) { status.text = error?.localizedDescription ?? "Advertising — start Windows receiver" }
 func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didSubscribeTo characteristic: CBCharacteristic) { status.text = "Windows subscribed — ready" }
 func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didUnsubscribeFrom characteristic: CBCharacteristic) { status.text = "Disconnected — waiting" }
}
