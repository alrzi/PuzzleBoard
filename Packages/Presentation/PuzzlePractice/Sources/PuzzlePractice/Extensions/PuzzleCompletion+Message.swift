// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation

extension PuzzleCompletion {
    func message(in discipline: Discipline, pieces: [Square: Piece]) -> String {
        let language = Bundle.module.preferredLocalizations.first.map(Locale.init(identifier:)) ?? .current
        let route = routeDescription(in: discipline, language: language)
        switch reason {
        case let .checkmate(mate):
            let king = BoardNotation.name(of: mate.king, in: discipline)
            let checkers = mate.checkers.compactMap { square -> String? in
                guard let piece = pieces[square] else {
                    return nil
                }
                let place = BoardNotation.name(of: square, in: discipline)
                let name = BoardNotation.name(of: piece)
                return String(localized: .checkmateCheckingPiece(name, place))
            }
            let names = checkers.formatted(.list(type: .and).locale(language))
            let subject = mate.checkers.contains(end) ? names.prefix(1).uppercased() + names.dropFirst()
                : String(localized: .checkmateDiscoveredCheck(route, names))
            let attack = checkers.count == 1
                ? String(localized: .checkmateSingleCheck(subject, king))
                : String(localized: .checkmateDoubleCheck(subject, king))
            if let escape = mate.escape, let guardPiece = pieces[escape.guardSquare] {
                let target = BoardNotation.name(of: escape.square, in: discipline)
                let guardSquare = BoardNotation.name(of: escape.guardSquare, in: discipline)
                let defender = BoardNotation.name(of: guardPiece)
                return String(localized: .checkmateCoveredEscape(attack, defender, guardSquare, target))
            }
            return String(localized: .checkmateNoEscape(attack))

        case let .promotion(square):
            let crown = BoardNotation.name(of: square, in: discipline)
            return String(localized: .completionPromotion(route, crown))

        case let .captures(captures):
            let taken = TrainingCountText.checkers(captures.taken)
            if captures.lost == 0 {
                return String(localized: .completionCapturesWithoutLoss(route, taken))
            }
            let net = TrainingCountText.checkers(captures.taken - captures.lost)
            return String(localized: .completionNetCaptures(route, taken, captures.lost, net))

        case .safeMove:
            return String(localized: .completionSafeMove(route))

        case .equality:
            return String(localized: .completionEquality(route))

        case .advantage:
            return String(localized: .completionAdvantage(route))

        case .winning:
            return String(localized: .completionWinning(route))

        case .lineCompleted:
            return String(localized: .completionLineCompleted(route))
        }
    }

    private func routeDescription(in discipline: Discipline, language: Locale) -> String {
        let origin = BoardNotation.name(of: start, in: discipline)
        let destination = BoardNotation.name(of: end, in: discipline)
        let stops = path.dropFirst().dropLast().map { BoardNotation.name(of: $0, in: discipline) }
        guard !stops.isEmpty else {
            return String(localized: .routeDirect(origin, destination))
        }
        let via = stops.formatted(.list(type: .and).locale(language))
        return String(localized: .routeVia(origin, via, destination))
    }
}
