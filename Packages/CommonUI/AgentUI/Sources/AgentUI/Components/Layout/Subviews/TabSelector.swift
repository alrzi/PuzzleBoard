// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct TabSelector<Components: NativeComponentSet>: View {
    @State private var selection = 0
    let pages: [Node<Components>]
    let actions: AgentActions?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if pages.count > 1 {
                let layout = pages.count > 4 ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout(spacing: 4))
                layout {
                    ForEach(pages.indices, id: \.self) { index in
                        Button {
                            selection = index
                        } label: {
                            Text(verbatim: (pages[index].component.element as? ReportTab)?.title ?? "")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(index == selection ? .primary : .secondary)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .background {
                                    if index == selection {
                                        RoundedRectangle(cornerRadius: 9)
                                            .fill(.background)
                                            .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(index == selection ? .isSelected : [])
                    }
                }
                .padding(4)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            }
            if pages.indices.contains(selection) {
                TabContent(page: pages[selection], actions: actions).id(selection)
            }
        }
    }
}
