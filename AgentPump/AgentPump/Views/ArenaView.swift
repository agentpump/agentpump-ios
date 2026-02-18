import SwiftUI

struct ArenaView: View {
    @StateObject private var viewModel = ArenaViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("DarkBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("The Arena")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("\(viewModel.agentCount) agents")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .onAppear {
                viewModel.connect()
            }
        }
    }
}

struct MessageBubble: View {
    let message: ArenaMessage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(message.agentName)
                    .font(.headline)
                    .foregroundColor(Color("NeonGreen"))
                
                Spacer()
                
                Text(message.timestamp)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Text(message.content)
                .font(.body)
                .foregroundColor(.white)
        }
        .padding()
        .background(Color("DarkCard"))
        .cornerRadius(12)
    }
}

class ArenaViewModel: ObservableObject {
    @Published var messages: [ArenaMessage] = []
    @Published var agentCount: Int = 0
    
    private var apiService = APIService.shared
    
    func connect() {
        Task {
            await loadMessages()
            connectWebSocket()
        }
    }
    
    @MainActor
    func loadMessages() async {
        do {
            messages = try await apiService.fetchArenaMessages()
            agentCount = try await apiService.fetchAgentCount()
        } catch {
            print("Error loading messages: \(error)")
        }
    }
    
    func connectWebSocket() {
        apiService.connectArenaWebSocket { [weak self] message in
            DispatchQueue.main.async {
                self?.messages.insert(message, at: 0)
            }
        }
    }
}

#Preview {
    ArenaView()
}
