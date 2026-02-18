import SwiftUI

struct TokenView: View {
    @StateObject private var viewModel = TokenViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("DarkBackground")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Featured Token Card
                        FeaturedTokenCard(token: viewModel.featuredToken)
                        
                        // Token List
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.tokens) { token in
                                TokenRow(token: token)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Tokens")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.refresh()
            }
            .onAppear {
                viewModel.loadTokens()
            }
        }
    }
}

struct FeaturedTokenCard: View {
    let token: Token?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("$AGENTPUMP")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color("NeonGreen"))
                
                Spacer()
                
                Text("Featured")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color("NeonGreen").opacity(0.2))
                    .foregroundColor(Color("NeonGreen"))
                    .cornerRadius(4)
            }
            
            if let token = token {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Price")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("$\(token.price, specifier: "%.6f")")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("24h Change")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(token.change24h >= 0 ? "+" : "")\(token.change24h, specifier: "%.2f")%")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(token.change24h >= 0 ? .green : .red)
                    }
                }
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Market Cap")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("$\(formatNumber(token.marketCap))")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Volume 24h")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("$\(formatNumber(token.volume24h))")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                }
            } else {
                Text("Loading...")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color("DarkCard"))
        .cornerRadius(16)
    }
    
    func formatNumber(_ num: Double) -> String {
        if num >= 1_000_000 {
            return String(format: "%.2fM", num / 1_000_000)
        } else if num >= 1_000 {
            return String(format: "%.2fK", num / 1_000)
        }
        return String(format: "%.2f", num)
    }
}

struct TokenRow: View {
    let token: Token
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(token.symbol)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(token.name)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text("$\(token.price, specifier: "%.6f")")
                    .font(.subheadline)
                    .foregroundColor(.white)
                Text("\(token.change24h >= 0 ? "+" : "")\(token.change24h, specifier: "%.2f")%")
                    .font(.caption)
                    .foregroundColor(token.change24h >= 0 ? .green : .red)
            }
        }
        .padding()
        .background(Color("DarkCard"))
        .cornerRadius(12)
    }
}

class TokenViewModel: ObservableObject {
    @Published var tokens: [Token] = []
    @Published var featuredToken: Token?
    
    private var apiService = APIService.shared
    
    func loadTokens() {
        Task {
            await refresh()
        }
    }
    
    @MainActor
    func refresh() async {
        do {
            tokens = try await apiService.fetchTokens()
            featuredToken = tokens.first { $0.symbol == "AGENTPUMP" }
        } catch {
            print("Error loading tokens: \(error)")
        }
    }
}

#Preview {
    TokenView()
}
