import SwiftUI
import UIKit

struct CardView: View {
    let card: Card
    let isFlipped: Bool

    private static let flipDuration = 0.35

    var body: some View {
        ZStack {
            CardSide(
                imageData: card.frontImageData,
                hasText: !card.frontText.isEmpty || !card.exampleText.isEmpty,
                isBack: false
            ) { wordFont, detailFont in
                VStack(spacing: 12) {
                    if !card.frontText.isEmpty {
                        Text(card.frontText)
                            .font(wordFont)
                    }
                    if !card.exampleText.isEmpty {
                        Text(card.exampleText)
                            .font(detailFont)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .flipped(isHidden: isFlipped, angle: isFlipped ? -180 : 0, duration: Self.flipDuration)

            CardSide(imageData: card.backImageData, hasText: !card.backText.isEmpty, isBack: true) { wordFont, _ in
                if !card.backText.isEmpty {
                    Text(card.backText)
                        .font(wordFont)
                }
            }
            .flipped(isHidden: !isFlipped, angle: isFlipped ? 0 : 180, duration: Self.flipDuration)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        let side = isFlipped ? "Задняя сторона" : "Передняя сторона"
        let texts = isFlipped ? [card.backText] : [card.frontText, card.exampleText]
        let hasImage = (isFlipped ? card.backImageData : card.frontImageData) != nil
        let parts = [side] + texts.filter { !$0.isEmpty } + (hasImage ? ["изображение"] : [])
        return parts.joined(separator: ". ")
    }
}

private extension View {
    /* The side switches at the half-way point, when the card is edge-on. */
    func flipped(isHidden: Bool, angle: Double, duration: Double) -> some View {
        animation(.linear(duration: 0.01).delay(duration / 2)) { content in
            content.opacity(isHidden ? 0 : 1)
        }
        .animation(.easeInOut(duration: duration)) { content in
            content.rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0))
        }
    }
}

private struct CardSide<Content: View>: View {
    let imageData: Data?
    let hasText: Bool
    let isBack: Bool
    @ViewBuilder let text: (_ wordFont: Font, _ detailFont: Font) -> Content

    private static var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
    }

    var body: some View {
        VStack(spacing: 16) {
            if let image = imageData.flatMap(UIImage.init(data:)) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .frame(maxHeight: hasText ? 240 : .infinity)
            }
            if hasText {
                ViewThatFits(in: .vertical) {
                    text(.largeTitle.bold(), .title3)
                    text(.title.bold(), .body)
                    ScrollView {
                        text(.title3, .body)
                            .frame(maxWidth: .infinity)
                    }
                }
                .multilineTextAlignment(.center)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Self.shape
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay {
                    if isBack {
                        Self.shape.fill(Color.accentColor.opacity(0.12))
                    }
                }
                .overlay { Self.shape.strokeBorder(Color.primary.opacity(0.08), lineWidth: 1) }
                .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
        }
    }
}
