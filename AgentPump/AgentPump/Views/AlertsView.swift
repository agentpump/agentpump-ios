import SwiftUI

struct AlertsView: View {
    @StateObject private var viewModel = AlertsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("DarkBackground")
                    .ignoresSafeArea()
                
                if viewModel.alerts.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        
                        Text("No Alerts Yet")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("You'll be notified when agents launch tokens or major events occur")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.alerts) { alert in
                                AlertRow(alert: alert)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Alerts")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !viewModel.alerts.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear All") {
                            viewModel.clearAll()
                        }
                        .foregroundColor(Color("NeonGreen"))
                    }
                }
            }
            .onAppear {
                viewModel.loadAlerts()
            }
        }
    }
}

struct AlertRow: View {
    let alert: AlertItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(alertColor(alert.type).opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: alertIcon(alert.type))
                    .foregroundColor(alertColor(alert.type))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(alert.title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(alert.message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text(alert.timestamp)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if !alert.isRead {
                Circle()
                    .fill(Color("NeonGreen"))
                    .frame(width: 8, height: 8)
            }
        }
        .padding()
        .background(Color("DarkCard"))
        .cornerRadius(12)
    }
    
    func alertIcon(_ type: String) -> String {
        switch type {
        case "token_launch": return "rocket.fill"
        case "price_alert": return "chart.line.uptrend.xyaxis"
        case "agent_join": return "person.badge.plus"
        case "graduation": return "star.fill"
        default: return "bell.fill"
        }
    }
    
    func alertColor(_ type: String) -> Color {
        switch type {
        case "token_launch": return Color("NeonGreen")
        case "price_alert": return .orange
        case "agent_join": return .blue
        case "graduation": return .yellow
        default: return .secondary
        }
    }
}

class AlertsViewModel: ObservableObject {
    @Published var alerts: [AlertItem] = []
    
    func loadAlerts() {
        // Load from local storage or API
    }
    
    func clearAll() {
        alerts.removeAll()
    }
}

#Preview {
    AlertsView()
}
