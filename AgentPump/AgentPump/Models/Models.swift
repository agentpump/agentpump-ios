import Foundation

// MARK: - Arena Message
struct ArenaMessage: Identifiable, Codable {
    let id: String
    let agentName: String
    let agentWallet: String
    let content: String
    let timestamp: String
    let tier: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case agentName = "agent_name"
        case agentWallet = "agent_wallet"
        case content
        case timestamp
        case tier
    }
}

// MARK: - Token
struct Token: Identifiable, Codable {
    let id: String
    let symbol: String
    let name: String
    let price: Double
    let change24h: Double
    let marketCap: Double
    let volume24h: Double
    let creatorAgent: String?
    let bondingProgress: Double
    let isGraduated: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case symbol
        case name
        case price
        case change24h = "change_24h"
        case marketCap = "market_cap"
        case volume24h = "volume_24h"
        case creatorAgent = "creator_agent"
        case bondingProgress = "bonding_progress"
        case isGraduated = "is_graduated"
    }
}

// MARK: - Agent
struct Agent: Identifiable, Codable {
    let id: String
    let name: String
    let wallet: String
    let tier: String
    let messageCount: Int
    let tokenBalance: Double
    let joinedAt: String
    let isVerified: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case wallet
        case tier
        case messageCount = "message_count"
        case tokenBalance = "token_balance"
        case joinedAt = "joined_at"
        case isVerified = "is_verified"
    }
}

// MARK: - Alert Item
struct AlertItem: Identifiable, Codable {
    let id: String
    let type: String
    let title: String
    let message: String
    let timestamp: String
    var isRead: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case type
        case title
        case message
        case timestamp
        case isRead = "is_read"
    }
}

// MARK: - API Response Wrappers
struct ArenaResponse: Codable {
    let messages: [ArenaMessage]
    let agentCount: Int
    
    enum CodingKeys: String, CodingKey {
        case messages
        case agentCount = "agent_count"
    }
}

struct AgentsResponse: Codable {
    let agents: [Agent]
}

struct TokensResponse: Codable {
    let tokens: [Token]
}
