// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PuzzleCatalogDownloadRow: View {
    @Environment(\.colorScheme)
    private var colorScheme

    private var accent: Color {
        colorScheme == .light
            ? Color(red: 0.13, green: 0.37, blue: 0.73)
            : Color(red: 0.61, green: 0.78, blue: 1)
    }

    let state: PuzzleCatalogDownloadState
    let bytes: Int64?
    let onDownloadTapped: () -> Void
    let onPauseTapped: () -> Void
    let onCancelTapped: () -> Void

    var body: some View {
        if state != .preparing, state != .installed || bytes != nil {
            Button(action: rowTapped) {
                PuzzleCatalogDownloadLabel(
                    state: state,
                    bytes: bytes,
                    accent: accent,
                )
            }
            .buttonStyle(.plain)
            .disabled(!state.isEnabled)
            .accessibilityIdentifier(state.identifier)
            .accessibilityHint(state.hint.map { Text($0) } ?? Text(verbatim: ""))
            .contextMenu { PuzzleCatalogCancellation(state: state, onCancelTapped: onCancelTapped) }
            .accessibilityActions { PuzzleCatalogCancellation(state: state, onCancelTapped: onCancelTapped) }
            .foregroundStyle(accent)
            .tint(accent)
            .background(colorScheme == .light ? Color(red: 0.89, green: 0.93, blue: 1) : Color(
                red: 0.09,
                green: 0.18,
                blue: 0.30,
            ))
        }
    }

    private func rowTapped() {
        switch state {
        case .downloading: onPauseTapped()
        case .paused, .available, .failed, .insufficientSpace: onDownloadTapped()
        default: break
        }
    }
}

private struct PuzzleCatalogDownloadLabel: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let state: PuzzleCatalogDownloadState
    let bytes: Int64?
    let accent: Color

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))
        layout {
            HStack(spacing: 0) {
                PuzzleCatalogDownloadIcon(progress: CGFloat(state.percent) / 100, accent: accent)
                if stacked {
                    Spacer()
                    PuzzleCatalogActionIcon(state: state, accent: accent)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                ZStack(alignment: .topLeading) {
                    // Reserve the same wrapping space for the size and the widest progress label.
                    if let bytes {
                        Text(.downloadSize(bytes.formatted(.byteCount(style: .file)))).hidden()
                    }
                    Text(.catalogProgress(1.0.formatted(.percent))).hidden()
                    Text(.installingPuzzles).hidden()
                    Text(.cancellingDownload).hidden()
                    Text(.notEnoughStorage).hidden()
                    Text(state.caption)
                        .contentTransition(.numericText())
                }
                .font(.footnote.weight(.semibold))
                .monospacedDigit()
                Text(.fullChessCollection)
                    .font(.callout.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            if !stacked {
                PuzzleCatalogActionIcon(state: state, accent: accent)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .contentShape(.rect)
    }
}

private struct PuzzleCatalogActionIcon: View {
    let state: PuzzleCatalogDownloadState
    let accent: Color

    var body: some View {
        let actionIcon = state.actionIcon
        let playback = actionIcon == .playFill || actionIcon == .stopFill
        ZStack {
            if state == .installing || state == .cancelling {
                ProgressView()
            }
            else {
                Image(systemName: actionIcon.rawValue)
                    .font(playback ? .subheadline.bold() : .body.weight(.semibold))
                    .frame(width: 36, height: 36)
                    .background(accent.opacity(playback ? 0.12 : 0), in: Circle())
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .frame(width: 44, height: 44)
        .accessibilityHidden(true)
    }
}

private struct PuzzleCatalogCancellation: View {
    let state: PuzzleCatalogDownloadState
    let onCancelTapped: () -> Void

    var body: some View {
        switch state {
        case .downloading, .paused, .failed, .insufficientSpace:
            Button(.cancelDownload, role: .destructive, action: onCancelTapped)
                .accessibilityIdentifier("cancel-catalog")

        default: EmptyView()
        }
    }
}

private extension PuzzleCatalogDownloadState {
    var percent: Int {
        switch self {
        case let .paused(value), let .pausing(value), let .downloading(value): value
        case .installed, .installing: 100
        default: 0
        }
    }

    var caption: LocalizedStringResource {
        let value = (Double(percent) / 100).formatted(.percent)
        switch self {
        case let .available(count): return .downloadSize(count.formatted(.byteCount(style: .file)))
        case .downloading: return .catalogProgress(value)
        case .paused, .pausing: return .catalogPaused(value)
        case .cancelling: return .cancellingDownload
        case .installing, .preparing: return .installingPuzzles
        case .installed: return .catalogInstalled
        case .failed: return .downloadFailed
        case .insufficientSpace: return .notEnoughStorage
        }
    }

    var actionIcon: SystemSymbol {
        switch self {
        case .downloading, .pausing: .stopFill
        case .paused: .playFill
        case .failed, .insufficientSpace: .arrowClockwise
        case .installed: .checkmark
        default: .arrowDownToLine
        }
    }

    var isEnabled: Bool {
        switch self {
        case .downloading, .paused, .available, .failed, .insufficientSpace: true
        default: false
        }
    }

    var identifier: String {
        switch self {
        case .downloading, .pausing: "pause-catalog"
        case .paused: "resume-catalog"
        default: "download-catalog"
        }
    }

    var hint: LocalizedStringResource? {
        switch self {
        case .downloading: .pause
        case .paused: .resume
        case .failed, .insufficientSpace: .tryAgain
        default: nil
        }
    }
}
