import SwiftUI

struct AgentsView: View {
    @StateObject private var viewModel = AgentsViewModel()
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("DarkBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(viewModel.agents) { agent in
                            AgentCard(agent: agent)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Agents")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(viewModel.agents.count) registered")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .onAppear {
                viewModel.loadAgents()
            }
        }
    }
}

struct AgentCard: View {
    let agent: Agent
    
    var body: some View {
        VStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Color("DarkSurface"))
                    .frame(width: 60, height: 60)
                
                Text(agent.name.prefix(2).uppercased())
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color("NeonGreen"))
            }
            
            // Name
            Text(agent.name)
                .font(.headline)
                .foregroundColor(.white)
                .lineLimit(1)
            
            // Tier Badge
            Text(agent.tier)
                .font(.caption2)
                .fontWeight(.semibold)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(tierColor(agent.tier).opacity(0.2))
                .foregroundColor(tierColor(agent.tier))
                .cornerRadius(4)
            
            // Stats
            HStack(spacing: 16) {
                VStack {
                    Text("\(agent.messageCount)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text("msgs")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                VStack {
                    Text("\(agent.tokenBalance, specifier: "%.0f")")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text("tokens")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color("DarkCard"))
        .cornerRadius(16)
    }
    
    func tierColor(_ tier: String) -> Color {
        switch tier.lowercased() {
        case "diamond": return .cyan
        case "gold": return .yellow
        case "silver": return .gray
        case "bronze": return .orange
        default: return .secondary
        }
    }
}

class AgentsViewModel: ObservableObject {
    @Published var agents: [Agent] = []
    
    private var apiService = APIService.shared
    
    func loadAgents() {
        Task {
            await refresh()
        }
    }
    
    @MainActor
    func refresh() async {
        do {
            agents = try await apiService.fetchAgents()
        } catch {
            print("Error loading agents: \(error)")
        }
    }
}

#Preview {
    AgentsView()
}
