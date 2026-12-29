// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SafariServices
import SwiftUI

struct ChatGPTBrowserView: UIViewControllerRepresentable {
    private let url: URL

    init(url: URL) {
        self.url = url
    }

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
