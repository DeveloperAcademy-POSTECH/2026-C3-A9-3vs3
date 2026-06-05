import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let isRecording: Bool
    let toggleRecognition: () -> Void
    let stopRecognition: () -> Void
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
                HStack(alignment: .center, spacing: selectedTab == 1 ? 36 : 12) {
                    ForEach(0..<tabs.count, id: \.self) { index in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.12)) {
                                if index == 1 && selectedTab == 1 {
                                    toggleRecognition()
                                } else {
                                    if selectedTab == 1 && isRecording {
                                        stopRecognition()
                                    }
                                    selectedTab = index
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
                                    // 다른 탭들의 기본 아이콘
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
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
}

#Preview {
    CustomTabBar(
        selectedTab: .constant(0),
        isRecording: false,
        toggleRecognition: {},
        stopRecognition: {}
    )
}
