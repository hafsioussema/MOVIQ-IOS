import Foundation
import SocketIO

class AICharacterSocketManager {
    static let shared = AICharacterSocketManager()
    
    private var manager: SocketManager?
    private var socket: SocketIOClient?
    
    private init() {}
    
    func connect(
        token: String,
        onMessage: @escaping (_ characterId: String, _ content: String) -> Void,
        onError: @escaping (String) -> Void = { _ in }
    ) {
        if socket?.status == .connected { return }
        
        guard let url = URL(string: APIService.shared.baseURL) else {
            onError("Invalid socket URL")
            return
        }
        
        let config: SocketIOClientConfiguration = [
            .log(false),
            .compress,
            .forceWebsockets(true),
            .extraHeaders(["Authorization": "Bearer \(token)"])
        ]
        
        let manager = SocketManager(socketURL: url, config: config)
        let socket = manager.defaultSocket
        
        socket.on(clientEvent: .connect) { _, _ in
            print("✅ Connected to AI character socket")
        }
        
        socket.on(clientEvent: .error) { data, _ in
            if let msg = data.first as? String {
                onError(msg)
            }
        }
        
        socket.on("receiveMessage") { data, _ in
            guard let dict = data.first as? [String: Any],
                  let characterId = dict["characterId"] as? String,
                  let content = dict["content"] as? String else { return }
            onMessage(characterId, content)
        }
        
        self.manager = manager
        self.socket = socket
        socket.connect()
    }
    
    func sendMessage(characterId: String, message: String) {
        guard let socket = socket, socket.status == .connected else { return }
        socket.emit("sendMessage", [
            "characterId": characterId,
            "message": message
        ])
    }
    
    func disconnect() {
        socket?.disconnect()
        socket = nil
        manager = nil
    }
}
