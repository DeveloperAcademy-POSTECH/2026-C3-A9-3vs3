import SwiftUI
import UIKit

enum HomeAnimationCatalog {
    static let names = [
        "homeCharacter1",
        "homeCharacter2",
        "homeCharacter3",
        "homeCharacter4"
    ]

    static func randomName(excluding currentName: String? = nil) -> String {
        let candidates = names.filter { $0 != currentName }
        return candidates.randomElement() ?? names[0]
    }

    static func scale(for resourceName: String) -> CGFloat {
        switch resourceName {
        case "homeCharacter2", "homeCharacter4":
            return 1.2
        default:
            return 1
        }
    }

}

struct RasterLottieView: View {
    let resourceName: String

    @State private var frames: [UIImage] = []
    @State private var currentFrame = 0
    @State private var frameRate = 1.0
    @State private var isPlaying = false
    @State private var playbackTask: Task<Void, Never>?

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
            playOnce()
        }
        .task(id: resourceName) {
            loadAnimation(resourceName: resourceName)
        }
        .onDisappear {
            playbackTask?.cancel()
        }
    }

    private func loadAnimation(resourceName: String) {
        playbackTask?.cancel()
        frames = []
        currentFrame = 0
        isPlaying = false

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
    }

    private func playOnce() {
        guard !isPlaying, frames.count > 1 else { return }

        isPlaying = true

        playbackTask = Task { @MainActor in
            let frameDuration = UInt64((1.0 / max(frameRate, 1.0)) * 1_000_000_000)

            for index in frames.indices {
                guard !Task.isCancelled else { return }

                currentFrame = index
                try? await Task.sleep(nanoseconds: frameDuration)
            }

            currentFrame = 0
            isPlaying = false
        }
    }
}
