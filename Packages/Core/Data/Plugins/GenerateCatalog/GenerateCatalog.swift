// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import PackagePlugin

@main
struct GenerateCatalog: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        let input = context.package.directoryURL.appendingPathComponent("Sources/PuzzleData/Resources/catalog.json")
        let output = context.pluginWorkDirectoryURL.appendingPathComponent("CatalogRelease.swift")
        let generator = try context.tool(named: "CatalogGenerator")
        return [
            .buildCommand(
                displayName: "Validate catalog.json and generate CatalogRelease.swift",
                executable: generator.url,
                arguments: [input.path, output.path],
                inputFiles: [input],
                outputFiles: [output],
            ),
        ]
    }
}
