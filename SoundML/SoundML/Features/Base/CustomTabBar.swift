import SwiftUI

struct CustomTabBar: View {
    @State private var selectedTab = 0
    @Namespace private var animationNamespace
    
    let tabs = [
        ("house", "홈"),
        ("mic", "마이크"),
        ("book.closed", "사전")
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color.white
            
                ZStack {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 50, height: 50)
                        .scaleEffect(selectedTab == 1 ? (geometry.size.height / 10) : 0.001)
                        .position(x: geometry.size.width / 2, y: (geometry.size.height / 2) - 70)
                }
                .frame(height: geometry.size.height / 2)
                .clipped()

                HStack(spacing: selectedTab == 1 ? 30 : 10) {
                    ForEach(0..<tabs.count, id: \.self) { index in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                selectedTab = index
                            }
                        }) {
                            ZStack {
                                if selectedTab == index {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(
                                            width: (selectedTab == 1 && index == 1) ? 86 : 48,
                                            height: (selectedTab == 1 && index == 1) ? 86 : 48
                                        )
                                        .matchedGeometryEffect(id: "bg", in: animationNamespace)
                                }
                                
                                if index == 1 && selectedTab == 1 {
                                    Image(systemName: "mic")
                                        .font(.system(size: 34, weight: .medium))
                                        .foregroundColor(.black)
                                } else {
                                    Image(systemName: tabs[index].0)
                                        .font(.system(size: 20, weight: .medium))
                                        .foregroundColor(selectedTab == index ? .black : .white)
                                }
                            }
                            .frame(
                                width: selectedTab == 1 ? ((index == 1) ? 120 : 50) : 50,
                                height: selectedTab == 1 ? ((index == 1) ? 120 : 50) : 55
                            )
                        }
                    }
                }
                .frame(width: selectedTab == 1 ? nil : 192, height: selectedTab == 1 ? 150 : 72)
                .background(selectedTab == 1 ? Color.clear : Color(red: 0.1, green: 0.1, blue: 0.1))
                .cornerRadius(80)
                .padding(.bottom, selectedTab == 1 ? 10 : 40)
                .zIndex(3)
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    CustomTabBar()
}
