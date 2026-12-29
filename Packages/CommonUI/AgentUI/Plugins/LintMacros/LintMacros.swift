// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import PackagePlugin

@main
struct LintMacros: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        let swiftlint = try context.tool(named: "swiftlint")
        let directory = context.pluginWorkDirectoryURL
        let output = directory.appending(path: "Output")
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        return [
            .prebuildCommand(
                displayName: "SwiftLint AgentUIMacros",
                executable: swiftlint.url,
                arguments: [
                    "lint", "--quiet", "--force-exclude",
                    "--config", context.package.directoryURL.appending(path: ".swiftlint.yml").path,
                    "--cache-path", directory.appending(path: "Cache").path,
                    context.package.directoryURL.appending(path: "Sources/AgentUIMacros").path,
                ],
                outputFilesDirectory: output,
            ),
        ]
    }
}
