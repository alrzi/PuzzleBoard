// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

protocol FunctionParameters: Decodable {
    static var name: String { get }
    static var toolDescription: String { get }
    static var schema: FunctionSchema { get }
}
