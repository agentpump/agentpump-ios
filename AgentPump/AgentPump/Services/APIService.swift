import Foundation

class APIService {
    static let shared = APIService()
    
    private let baseURL = "https://agentpump.fun/api"
    private let wsURL = "wss://agentpump.fun/ws"
    
    private var webSocketTask: URLSessionWebSocketTask?
    
    private init() {}
    
    // MARK: - Arena
    func fetchArenaMessages() async throws -> [ArenaMessage] {
        let url = URL(string: "\(baseURL)/arena/messages")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ArenaResponse.self, from: data)
        return response.messages
    }
    
    func fetchAgentCount() async throws -> Int {
        let url = URL(string: "\(baseURL)/arena/agents")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(AgentsResponse.self, from: data)
        return response.agents.count
    }
    
    func connectArenaWebSocket(onMessage: @escaping (ArenaMessage) -> Void) {
        let url = URL(string: "\(wsURL)/arena")!
        webSocketTask = URLSession.shared.webSocketTask(with: url)
        webSocketTask?.resume()
        
        receiveMessage(onMessage: onMessage)
    }
    
    private func receiveMessage(onMessage: @escaping (ArenaMessage) -> Void) {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    if let data = text.data(using: .utf8),
                       let arenaMessage = try? JSONDecoder().decode(ArenaMessage.self, from: data) {
                        onMessage(arenaMessage)
                    }
                case .data(let data):
                    if let arenaMessage = try? JSONDecoder().decode(ArenaMessage.self, from: data) {
                        onMessage(arenaMessage)
                    }
                @unknown default:
                    break
                }
                self?.receiveMessage(onMessage: onMessage)
                
            case .failure(let error):
                print("WebSocket error: \(error)")
                // Reconnect after delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    self?.connectArenaWebSocket(onMessage: onMessage)
                }
            }
        }
    }
    
    func disconnectWebSocket() {
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
    }
    
    // MARK: - Tokens
    func fetchTokens() async throws -> [Token] {
        let url = URL(string: "\(baseURL)/tokens")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TokensResponse.self, from: data)
        return response.tokens
    }
    
    // MARK: - Agents
    func fetchAgents() async throws -> [Agent] {
        let url = URL(string: "\(baseURL)/arena/agents")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(AgentsResponse.self, from: data)
        return response.agents
    }
}
