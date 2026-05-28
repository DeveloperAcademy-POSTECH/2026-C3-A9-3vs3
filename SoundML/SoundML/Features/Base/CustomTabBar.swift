//import SwiftUI
//struct CustomTabBar: View {
//    @State private var selectedTab = 0
//    @Namespace private var animationNamespace
//    
//    // 상태 관리 변수들
//    @State private var isMicActive = false
//    @State private var isRecording = false // 마이크 두 번째 탭(녹음 중) 상태
//    @State private var isPulsing = false   // 파동 애니메이션 상태
//    
//    let tabs = [
//        ("house", "홈"),
//        ("mic", "마이크"),
//        ("book.closed", "사전")
//    ]
//
//    var body: some View {
//        GeometryReader { geometry in
//            ZStack(alignment: .bottom) {
//                // 1. 기본 배경 및 메인 뷰
//                Color.white
//                
//                Group {
//                    if selectedTab == 0 { //홈뷰
//                    }
//                    else if selectedTab == 2 { //사전뷰
//                    }
//                }
//                .frame(width: geometry.size.width, height: geometry.size.height)
//                
//                // 2. 검은색 확산 배경
//                ZStack {
//                    Circle()
//                        .fill(Color.black)
//                        .frame(width: 50, height: 50)
//                        .scaleEffect(isMicActive ? (geometry.size.height / 10) : 0.001)
//                        .position(x: geometry.size.width / 2, y: (geometry.size.height / 2) - 70)
//                }
//                .frame(height: geometry.size.height / 2)
//                .clipped()
//                
//                if isMicActive {
//                    //마이크뷰
//                }
//                //커스텀 탭바
//                HStack(spacing: isMicActive ? 30 : 0) {
//                    ForEach(0..<tabs.count, id: \.self) { index in
//                        Button(action: {
//                            withAnimation(.spring(response: 0.4, dampingFraction: 0.55)) {
//                                if index == 1 {
//                                    if isMicActive {
//                                        // 마이크 뷰가 열려있을 때 누르면 녹음 상태 토글
//                                        isRecording.toggle()
//                                        // 파동 애니메이션 트리거
//                                        isPulsing = isRecording
//                                    } else {
//                                        // 처음 열 때
//                                        selectedTab = index
//                                        isMicActive = true
//                                        isRecording = false
//                                        isPulsing = false
//                                    }
//                                } else {
//                                    // 다른 탭 선택 시
//                                    selectedTab = index
//                                    isMicActive = false
//                                    isRecording = false
//                                    isPulsing = false
//                                }
//                            }
//                        }) {
//                            ZStack {
//                                // 5-1. 배경 원 처리
//                                if selectedTab == index {
//                                    // 바탕 흰색 원 (파동 애니메이션 삭제)
//                                    Circle()
//                                        .fill(Color.white)
//                                        .frame(
//                                            width: (isMicActive && index == 1) ? 86 : 42,
//                                            height: (isMicActive && index == 1) ? 86 : 42
//                                        )
//                                        .matchedGeometryEffect(id: "bg", in: animationNamespace)
//                                }
//                                
//                                // 5-2. 아이콘 처리
//                                if index == 1 && isRecording {
//                                    // 녹음 중일 때 보이는 아이콘을 마이크 아이콘으로 변경 (파동 애니메이션 삭제)
//                                    Image(systemName: "mic.fill")
//                                        .font(.system(size: 32, weight: .medium))
//                                        .foregroundColor(.black)
//                                } else if index == 1 && isMicActive {
//                                    // 마이크 활성화(녹음 대기) 상태의 아이콘
//                                    Image(systemName: "mic")
//                                        .font(.system(size: 32, weight: .medium))
//                                        .foregroundColor(.black)
//                                } else {
//                                    // 평상시 일반 아이콘
//                                    Image(systemName: tabs[index].0)
//                                        .font(.system(size: 18, weight: .medium))
//                                        .foregroundColor(selectedTab == index ? .black : .white)
//                                }
//                            }
//                            .frame(
//                                width: isMicActive ? ((index == 1) ? 86 : 50) : (150 / 3),
//                                height: isMicActive ? ((index == 1) ? 86 : 50) : 55
//                            )
//                        }
//                    }
//                }
//                .frame(width: isMicActive ? nil : 158, height: isMicActive ? 90 : 55)
//                .background(isMicActive ? Color.clear : Color(red: 0.1, green: 0.1, blue: 0.1))
//                .cornerRadius(80)
//                .padding(.bottom, 40)
//                .zIndex(3)
//            }
//        }
//        .ignoresSafeArea()
//    }
//}
//
//#Preview {
//    CustomTabBar()
//}
