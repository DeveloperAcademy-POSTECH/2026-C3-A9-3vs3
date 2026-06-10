import SwiftUI
import UIKit

struct RasterLottieView: View {
    let resourceName: String
    let isPlaying: Bool
    let onTap: () -> Void

    @State private var frames: [UIImage] = []
    @State private var currentFrame = 0
    @State private var frameRate = 1.0
    @State private var playbackTask: Task<Void, Never>?

    init(
        resourceName: String,
        isPlaying: Bool = false,
        onTap: @escaping () -> Void = {}
    ) {
        self.resourceName = resourceName
        self.isPlaying = isPlaying
        self.onTap = onTap
    }

    var body: some View {
        ZStack {
            Color.white

            Group {
                if frames.indices.contains(currentFrame) {
                    Image(uiImage: frames[currentFrame])
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Image("Character")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }
            }
            .frame(width: 140, height: 140)
            .scaleEffect(HomeAnimationCatalog.scale(for: resourceName))
        }
        .frame(width: 140, height: 140)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture {
            playLoop()
            onTap()
        }
        .task(id: resourceName) {
            loadAnimation(resourceName: resourceName)
        }
        .onChange(of: isPlaying) { _, newValue in
            if newValue {
                playLoop()
            } else {
                stopPlayback()
            }
        }
        .onDisappear {
            stopPlayback()
        }
    }

    private func loadAnimation(resourceName: String) {
        playbackTask?.cancel()
        frames = []
        currentFrame = 0

        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let assets = object["assets"] as? [[String: Any]] else {
            return
        }

        let decodedFrames = assets.compactMap { asset -> (index: Int, image: UIImage)? in
            guard let identifier = asset["id"] as? String,
                  let index = Int(identifier.replacingOccurrences(of: "fr_", with: "")),
                  let encodedImage = asset["p"] as? String,
                  let commaIndex = encodedImage.firstIndex(of: ","),
                  let imageData = Data(base64Encoded: String(encodedImage[encodedImage.index(after: commaIndex)...])),
                  let image = UIImage(data: imageData) else {
                return nil
            }

            return (index, image)
        }
        .sorted { $0.index < $1.index }
        .map(\.image)

        guard !decodedFrames.isEmpty else { return }

        frames = decodedFrames
        frameRate = object["fr"] as? Double ?? 1.0
        currentFrame = 0

        if isPlaying {
            playLoop()
        }
    }

    private func playLoop() {
        guard playbackTask == nil, frames.count > 1 else { return }

        playbackTask = Task { @MainActor in
            let frameDuration = UInt64((1.0 / max(frameRate, 1.0)) * 1_000_000_000)

            while !Task.isCancelled {
                for index in frames.indices {
                    guard !Task.isCancelled else { return }

                    currentFrame = index
                    try? await Task.sleep(nanoseconds: frameDuration)
                }
            }
        }
    }

    private func stopPlayback() {
        playbackTask?.cancel()
        playbackTask = nil
        currentFrame = 0
    }
}
