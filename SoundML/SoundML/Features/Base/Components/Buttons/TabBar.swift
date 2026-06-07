//
//  TabBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct TabBar: View {
    @Binding var selectedTab: Int
    let namespace: Namespace.ID
    let isRecording: Bool
    let audioLevel: CGFloat
    let toggleRecognition: () -> Void
    let stopRecognition: () -> Void
    @Namespace private var activeCircleNamespace

    var body: some View {
        ZStack {
            HStack(alignment: .center, spacing: selectedTab == 1 ? 24 : 12) {
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        if selectedTab == 1 && isRecording {
                            #if DEBUG
                            print("[TabBar] Recording stopped because user moved from Speech tab to Home tab.")
                            #endif
                            stopRecognition()
                        }
                        selectedTab = 0
                    }
                }) {
                    Image("Home")
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundStyle(selectedTab == 0 ? .black : .white)
                        .padding(.all, selectedTab == 1 ? 24 : 12)
                        .background {
                            if selectedTab == 0 {
                                Circle().fill(.white)
                                    .matchedGeometryEffect(id: "activeCircle", in: activeCircleNamespace)
                            }
                        }
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    if selectedTab == 1 {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            toggleRecognition()
                        }
                    } else {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            selectedTab = 1
                        }
                    }
                }) {
                    ZStack {
                        if selectedTab == 1 && isRecording {
                            Circle()
                                .fill(.white)
                                .frame(width: 96, height: 96)
                                .scaleEffect(1 + min(max(audioLevel, 0), 1) * 0.25)
                                .animation(.linear(duration: 0.08), value: audioLevel)
                        }
                        if selectedTab == 1 {
                            Circle()
                                .fill(isRecording ? Color("BG#2") : .white)
                                .frame(width: 76, height: 76)
                                .matchedGeometryEffect(id: "activeCircle", in: activeCircleNamespace)
                        }
                        Image(selectedTab == 1 && isRecording ? "SoundIcon" : "Mic")
                            .renderingMode(.template)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: selectedTab == 1 ? 36 : 24, height: selectedTab == 1 ? 36 : 24)
                            .foregroundStyle(selectedTab == 1 ? (isRecording ? .white : .black) : .white)
                    }
                    .frame(width: selectedTab == 1 ? 76 : 24, height: selectedTab == 1 ? 76 : 24)
                    .padding(.all, selectedTab == 1 ? 0 : 12)
                }
                .buttonStyle(.plain)
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        if selectedTab == 1 && isRecording {
                            #if DEBUG
                            print("[TabBar] Recording stopped because user moved from Speech tab to Dictionary tab.")
                            #endif
                            stopRecognition()
                        }
                        selectedTab = 2
                    }
                }) {
                    Image("Book")
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundStyle(selectedTab == 2 ? .black : .white)
                        .padding(.all, selectedTab == 1 ? 24 : 12)
                        .background {
                            if selectedTab == 2 {
                                Circle().fill(.white)
                                    .matchedGeometryEffect(id: "activeCircle", in: activeCircleNamespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.all, 12)
        .background {
            if selectedTab != 1 {
                RoundedRectangle(cornerRadius: 100)
                    .foregroundStyle(Color("BG#2"))
                    .matchedGeometryEffect(id: "tabBarBackground", in: namespace)
            }
        }
    }
}
