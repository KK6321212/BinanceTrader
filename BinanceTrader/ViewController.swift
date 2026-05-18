
import UIKit

class ViewController: UIViewController {
    
    private var statusLabel: UILabel!
    private var signalTableView: UITableView!
    private var signals: [Signal] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.backgroundColor = UIColor.white
        
        self.setupStatusLabel()
        self.setupTableView()
        
        WebSocketManager.shared.delegate = self
        WebSocketManager.shared.connect()
    }
    
    private func setupStatusLabel() {
        statusLabel = UILabel()
        statusLabel.text = "WS Signal - Disconnected"
        statusLabel.textColor = UIColor.black
        statusLabel.textAlignment = NSTextAlignment.center
        statusLabel.font = UIFont.systemFont(ofSize: 18, weight: UIFont.Weight.bold)
        statusLabel.backgroundColor = UIColor.lightGray
        statusLabel.layer.cornerRadius = 8
        statusLabel.clipsToBounds = true
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(statusLabel)
        
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 20),
            statusLabel.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -20),
            statusLabel.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupTableView() {
        signalTableView = UITableView(frame: CGRect.zero, style: UITableView.Style.plain)
        signalTableView.translatesAutoresizingMaskIntoConstraints = false
        signalTableView.register(UITableViewCell.self, forCellReuseIdentifier: "SignalCell")
        signalTableView.dataSource = self
        signalTableView.backgroundColor = UIColor.white
        signalTableView.separatorStyle = UITableViewCell.SeparatorStyle.singleLine
        self.view.addSubview(signalTableView)
        
        NSLayoutConstraint.activate([
            signalTableView.topAnchor.constraint(equalTo: self.statusLabel.bottomAnchor, constant: 20),
            signalTableView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            signalTableView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            signalTableView.bottomAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
}

extension ViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return signals.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: UITableViewCell.CellStyle.subtitle, reuseIdentifier: "SignalCell")
        
        let signal = signals[indexPath.row]
        
        cell.textLabel?.text = "#\(signal.seq) \(signal.symbol)"
        cell.textLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        cell.textLabel?.textColor = UIColor.black
        
        cell.detailTextLabel?.text = "\(signal.action) | \(signal.period) | Qty: \(signal.qty)"
        cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 14)
        cell.detailTextLabel?.textColor = UIColor.darkGray
        
        cell.backgroundColor = UIColor.white
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}

extension ViewController: WebSocketManagerDelegate {
    func didConnect() {
        DispatchQueue.main.async {
            self.statusLabel.text = "WS Signal - Connected"
            self.statusLabel.backgroundColor = UIColor.green
            self.statusLabel.textColor = UIColor.white
        }
    }
    
    func didDisconnect(error: Error?) {
        DispatchQueue.main.async {
            self.statusLabel.text = "WS Signal - Disconnected"
            self.statusLabel.backgroundColor = UIColor.red
            self.statusLabel.textColor = UIColor.white
        }
    }
    
    func didReceiveSignal(_ signal: Signal) {
        DispatchQueue.main.async {
            self.signals.insert(signal, at: 0)
            
            if self.signals.count > 100 {
                self.signals.removeLast()
            }
            
            self.signalTableView.reloadData()
        }
    }
    
    func didReceiveWelcome(_ message: WelcomeMessage) {
        DispatchQueue.main.async {
            self.statusLabel.text = "WS Signal - Connected"
            self.statusLabel.backgroundColor = UIColor.green
            self.statusLabel.textColor = UIColor.white
        }
    }
    
    func didReceiveStatus(_ message: StatusMessage) {
    }
    
    func didReceiveError(_ error: Error) {
    }
}
