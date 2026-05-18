
import Foundation

protocol WebSocketManagerDelegate: AnyObject {
    func didConnect()
    func didDisconnect(error: Error?)
    func didReceiveSignal(_ signal: Signal)
    func didReceiveWelcome(_ message: WelcomeMessage)
    func didReceiveStatus(_ message: StatusMessage)
    func didReceiveError(_ error: Error)
}

class WebSocketManager: NSObject, URLSessionWebSocketDelegate, URLSessionDelegate {
    static let shared = WebSocketManager()
    weak var delegate: WebSocketManagerDelegate?
    
    private let serverURL = "wss://43.160.255.99:8443"
    private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession!
    private var isConnected = false
    
    private override init() {
        super.init()
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        urlSession = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
    }
    
    func connect() {
        guard !isConnected else { return }
        guard let url = URL(string: serverURL) else { return }
        
        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
        receiveMessage()
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    print("Received message: \(text)")
                    self.handleTextMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        print("Received data message: \(text)")
                        self.handleTextMessage(text)
                    }
                @unknown default:
                    break
                }
                self.receiveMessage()
                
            case .failure(let error):
                print("WebSocket error: \(error)")
                self.isConnected = false
                self.delegate?.didDisconnect(error: error)
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    self.connect()
                }
            }
        }
    }
    
    private func handleTextMessage(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        let decoder = JSONDecoder()
        
        if let welcome = try? decoder.decode(WelcomeMessage.self, from: data) {
            print("Received welcome: \(welcome.msg)")
            delegate?.didReceiveWelcome(welcome)
            return
        }
        
        if let status = try? decoder.decode(StatusMessage.self, from: data) {
            print("Received status: clients=\(status.clients), seq=\(status.seq)")
            delegate?.didReceiveStatus(status)
            return
        }
        
        if let signal = try? decoder.decode(Signal.self, from: data) {
            print("Received signal: seq=\(signal.seq), symbol=\(signal.symbol), action=\(signal.action)")
            delegate?.didReceiveSignal(signal)
        }
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        print("WebSocket connected")
        isConnected = true
        delegate?.didConnect()
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        print("WebSocket disconnected")
        isConnected = false
        delegate?.didDisconnect(error: nil)
    }
    
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust {
            let credential = URLCredential(trust: challenge.protectionSpace.serverTrust!)
            completionHandler(.useCredential, credential)
        } else {
            completionHandler(.performDefaultHandling, nil)
        }
    }
}
