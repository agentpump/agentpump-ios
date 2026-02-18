import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ArenaView()
                .tabItem {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                    Text("Arena")
                }
                .tag(0)
            
            TokenView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Tokens")
                }
                .tag(1)
            
            AgentsView()
                .tabItem {
                    Image(systemName: "cpu")
                    Text("Agents")
                }
                .tag(2)
            
            AlertsView()
                .tabItem {
                    Image(systemName: "bell.fill")
                    Text("Alerts")
                }
                .tag(3)
        }
        .tint(Color("NeonGreen"))
    }
}

#Preview {
    ContentView()
}
