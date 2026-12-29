// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingCapabilitiesParameters: FunctionParameters {
    static let name = "list_capabilities"
    static let schema = FunctionSchema.empty
    static let toolDescription = """
    List supported charts, games, metrics and groupings for example questions. No personal data is read.
    Use only for help about what the training assistant can show or draw.
    """
}
