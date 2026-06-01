import SwiftUI

struct CustomTabBar: View {
    @State private var selectedTab = 0
    @State private var isRecording = false
    @State private var pulseAnim = false
    @Namespace private var animationNamespace
    
    let tabs = [
        ("Home", "홈"),
        ("Mic", "마이크"),
        ("Book", "사전")
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {

                ZStack {
                    if selectedTab == 0 {
                        HomeView()
                    } else if selectedTab == 1 {
                        Color.white.ignoresSafeArea()
                    } else if selectedTab == 2 {
                        Color.white.ignoresSafeArea() 
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
                ZStack {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 50, height: 50)
                        .scaleEffect(selectedTab == 1 ? (geometry.size.height / 10) : 0.001)
                        .position(x: geometry.size.width / 2, y: (geometry.size.height / 2) - 70)
                }
                .frame(height: geometry.size.height / 2)
                .clipped()

                // 3. 탭 버튼 영역
                HStack(alignment: .center, spacing: selectedTab == 1 ? 36 : 12) {
                    ForEach(0..<tabs.count, id: \.self) { index in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                if index == 1 && selectedTab == 1 {
                                    isRecording.toggle()
                                } else {
                                    selectedTab = index
                                    isRecording = false
                                }
                            }
                        }) {
                            ZStack {
                                if selectedTab == index {
                                    if index == 1 && isRecording {
                                        Circle()
                                            .foregroundStyle(.white)
                                            .frame(width: pulseAnim ? 120 : 96, height: pulseAnim ? 120 : 96)
                                            .onAppear {
                                                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                                                    pulseAnim = true
                                                }
                                            }
                                            .onDisappear {
                                                pulseAnim = false
                                            }
                                    }
                                    
                                    Circle()
                                        .foregroundStyle((index == 1 && isRecording) ? .black : .white)
                                        .frame(
                                            width: (selectedTab == 1 && index == 1) ? 72 : 48,
                                            height: (selectedTab == 1 && index == 1) ? 72 : 48
                                        )
                                        .matchedGeometryEffect(id: "bg", in: animationNamespace)
                                }
                                
                                if index == 1 && selectedTab == 1 {
                                    if isRecording {
                                        Image("SoundIcon")
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 36, height: 36)
                                    } else {
                                        Image(tabs[index].0)
                                            .renderingMode(.template)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 36, height: 36)
                                            .foregroundStyle(.black)
                                    }
                                } else {
                                    Image(tabs[index].0)
                                        .renderingMode(.template)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 24, height: 24)
                                        .foregroundStyle(selectedTab == index ? .black : .white)
                                }
                            }
                            .frame(width: 48, height: 48)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.all, selectedTab == 1 ? 0 : 12)
                .frame(width: selectedTab == 1 ? 216 : 192, height: selectedTab == 1 ? 72 : 72)
                .background {
                    if selectedTab == 1 {
                        Color.clear
                    } else {
                        RoundedRectangle(cornerRadius: 100)
                            .foregroundStyle(Color("BG#2"))
                    }
                }
                .padding(.bottom, selectedTab == 1 ? 58 : 34)
                .zIndex(3)
            }
        }
        .ignoresSafeArea()
    }
}
#Preview {
    CustomTabBar()
}
