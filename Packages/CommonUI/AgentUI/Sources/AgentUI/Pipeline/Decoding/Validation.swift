// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public extension GeneratedContent {
    /// Check object keys and guide rules here. Generable decodes each value once.
    func validateProperties(_ fields: [String: GenerationSchema.Property]) throws(UIIssue) {
        guard case let .object(values) = self else {
            throw UIIssue(path: .document, reason: .expectedObject)
        }
        if let extra = values.keys.lazy.filter({ fields[$0] == nil }).min() {
            throw UIIssue(path: .named(extra), reason: .unknownProperty)
        }
        var failure: (name: String, issue: UIIssue)?
        for (name, field) in fields {
            do {
                try field.validate(values[name], at: name)
            }
            catch {
                if failure.map({ name < $0.name }) ?? true {
                    failure = (name, error)
                }
            }
        }
        if let failure {
            throw failure.issue
        }
    }
}

private extension GenerationSchema.Property {
    func validate(_ input: GeneratedContent?, at name: String) throws(UIIssue) {
        guard let value = input else {
            if isRequired {
                throw UIIssue(path: .named(name), reason: .missingProperty)
            }
            return
        }
        if case .null = value {
            throw UIIssue(path: .named(name), reason: .omitUnusedProperties)
        }
        for rule in rules {
            guard rule.allows(value) else {
                throw UIIssue(path: .named(name), reason: rule.failureMessage)
            }
            guard rule == .action || rule == .flag,
                  case let .choices(allowed) = valueSchema,
                  case let .string(key) = value
            else {
                continue
            }
            guard allowed.contains(key) else {
                throw UIIssue(path: .named(name), reason: .unavailableActionOrFlag)
            }
        }
    }
}

private extension GenerationSchema.Property.Rule {
    var failureMessage: LocalizedStringResource {
        switch self {
        case let .minimum(bound): .minimumValue(String(bound))
        case let .maximum(bound): .maximumValue(String(bound))
        case let .minCount(count): .minimumCount(count)
        case let .maxCount(count): .maximumCount(count)
        case .action: .expectedAction
        case .flag: .expectedFlag
        case .description: .expectedDescription
        }
    }

    func allows(_ value: GeneratedContent) -> Bool {
        switch (self, value) {
        case let (.minimum(bound), .number(n)): n >= bound
        case let (.minimum(bound), .integer(n)): Double(n) >= bound
        case let (.maximum(bound), .number(n)): n <= bound
        case let (.maximum(bound), .integer(n)): Double(n) <= bound
        case let (.minCount(size), .string(text)): text.unicodeScalars.count >= size
        case let (.maxCount(size), .string(text)): text.unicodeScalars.count <= size
        case let (.minCount(size), .array(values)): values.count >= size
        case let (.maxCount(size), .array(values)): values.count <= size
        case (.description, _), (.action, .string), (.flag, .string): true
        default: false
        }
    }
}
