// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

public extension EnvironmentValues {
    @Entry var playerPieceSet = PlayerPieceSet.classic
}

public struct BoardPiece: View {
    private let image: ImageResource

    public init(piece: Piece, pieceSet: PlayerPieceSet) {
        image = Self.resource(for: piece, pieceSet: pieceSet)
    }

    public var body: some View {
        Image(image)
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true)
    }

    public static func resource(for piece: Piece, pieceSet: PlayerPieceSet) -> ImageResource {
        let imageName: String
        if pieceSet == .classic {
            let color = piece.isWhite ? "white" : "black"
            imageName = "\(color)-\(piece.kind.rawValue)"
        }
        else {
            let kind: PieceKind = piece.kind == .man ? .pawn : piece.kind
            imageName = "\(pieceSet.rawValue)-\(kind.rawValue)"
        }
        return ImageResource(name: imageName, bundle: .module)
    }
}
