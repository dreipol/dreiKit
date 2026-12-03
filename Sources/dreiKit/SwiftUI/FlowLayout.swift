//
//  FlowLayout.swift
//  dreiKit
//
//  Created by Laila Becker on 01.12.2026.
//

import SwiftUI

/// Places its subviews next to each other and wraps them into a new line when the available width is used up.
@available(iOS 16, *)
public struct FlowLayout: Layout {
    private let spacing: CGFloat
    private let lineSpacing: CGFloat

    /// - Parameters:
    ///   - spacing: The horizontal spacing between two subviews in the same line.
    ///   - lineSpacing: The vertical spacing between two lines.
    public init(spacing: CGFloat, lineSpacing: CGFloat) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        let size = arrange(subviews: subviews, width: width).size
        return CGSize(width: proposal.width ?? size.width, height: size.height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let offsets = arrange(subviews: subviews, width: bounds.width).offsets
        for (subview, offset) in zip(subviews, offsets) {
            subview.place(
                at: CGPoint(x: bounds.minX + offset.x, y: bounds.minY + offset.y),
                anchor: .topLeading,
                proposal: .unspecified
            )
        }
    }

    private func arrange(subviews: Subviews, width: CGFloat) -> (offsets: [CGPoint], size: CGSize) {
        var offsets: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0 && currentX + size.width > width {
                currentX = 0
                currentY += lineHeight + lineSpacing
                lineHeight = 0
            }
            offsets.append(CGPoint(x: currentX, y: currentY))
            currentX += size.width
            maxWidth = max(maxWidth, currentX)
            currentX += spacing
            lineHeight = max(lineHeight, size.height)
        }

        return (offsets, CGSize(width: maxWidth, height: currentY + lineHeight))
    }
}

@available(iOS 16, *)
struct FlowLayout_Previews: PreviewProvider {
    static var previews: some View {
        FlowLayout(spacing: 10, lineSpacing: 10) {
            ForEach(["Kunst & Kultur", "Märkte & Feste", "Musik", "Sport & Bewegung", "Sonstiges"], id: \.self) {
                Text($0)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().stroke())
            }
        }
        .padding()
    }
}
