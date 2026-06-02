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
                
                // 1. 바탕 화면 영역 (애니메이션 가림 방지용 최하단 레이어)
                ZStack {
                    if selectedTab == 0 {
                        HomeView()
                    } else if selectedTab == 2 {
                        Color.white.ignoresSafeArea()
                    } else {
                        Color.white.ignoresSafeArea()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // 2. 검은색 원 배경 (마이크 탭 선택 시 애니메이션과 함께 확장됨)
                ZStack {
                    Circle()
                        .fill(Color.BG_2)
                        .frame(width: 50, height: 50)
                        .scaleEffect(selectedTab == 1 ? (geometry.size.height / 10) : 0.001)
                        .position(x: geometry.size.width / 2, y: (geometry.size.height / 2) - 70)
                }
                .frame(height: geometry.size.height / 2)
                .clipped()

                // 3. 텍스트 레이어 (MicView가 확장된 원 위로 부드럽게 나타남)
                if selectedTab == 1 {
                    MicView()
                        .transition(.opacity)
                }

                // 4. 탭 버튼 영역 (기존 사용자가 맞춘 에셋과 사이즈 코드로 원복)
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
                                        .foregroundStyle((index == 1 && isRecording) ? .BG_2 : .white)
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
            }
            .animation(.easeInOut(duration: 0.25), value: selectedTab)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    CustomTabBar()
}
