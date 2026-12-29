// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct TrackListView: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let model: TrackListModel
    let onDisciplineSelected: (Discipline) -> Void

    var body: some View {
        let layout = typeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 12) {
            Text(.games)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            if let chess = model.tracks.first(where: { $0.discipline == .chess }) {
                VStack(spacing: 0) {
                    TrackRow(track: chess, onDisciplineSelected: onDisciplineSelected)
                    PuzzleCatalogDownloadRow(
                        state: model.downloadState,
                        bytes: model.downloadBytes,
                        onDownloadTapped: model.downloadTapped,
                        onPauseTapped: model.pauseTapped,
                        onCancelTapped: model.cancelTapped,
                    )
                }
                .clipShape(.rect(cornerRadius: 22))
            }
            layout {
                ForEach(model.tracks) { track in
                    if track.discipline != .chess {
                        TrackRow(track: track, onDisciplineSelected: onDisciplineSelected)
                            .clipShape(.rect(cornerRadius: 22))
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
