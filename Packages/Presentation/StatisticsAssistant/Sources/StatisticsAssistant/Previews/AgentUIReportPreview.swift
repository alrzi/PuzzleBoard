// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import AgentUI
    import SwiftUI

    private let reportLocales = [Locale(identifier: "ru"), Locale(identifier: "en")]

    private struct AgentUIReportPreview: View {
        private let report: AgentUI.Document<ReplyComponent>?

        init(json: String) {
            report = try? ReplyCatalog().decode(Data(json.utf8)).document
        }

        var body: some View {
            Group {
                if let report {
                    DocumentView(document: report, actions: nil)
                }
                else {
                    Text(.previewInvalid)
                }
            }
            .padding(16)
            .frame(width: 390)
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }

    nonisolated extension String.StringInterpolation {
        mutating func appendInterpolation(json resource: LocalizedStringResource, locale: Locale) {
            let value = Bundle.module.localizedString(
                forKey: resource.key,
                value: nil,
                table: resource.table,
                localizations: [locale.language],
            )
            guard let data = try? JSONEncoder().encode(value), let json = String(data: data, encoding: .utf8) else {
                preconditionFailure("Cannot encode a localized JSON string")
            }
            appendLiteral(json)
        }
    }

    #Preview(String(localized: .previewWeek), traits: .sizeThatFitsLayout, arguments: reportLocales) { locale in
        AgentUIReportPreview(json: """
        {
          "version": 1,
          "root": {
            "type": "card",
            "slots": {
              "header": [{"type":"text","props":{
                "value":\(json: .previewWeek, locale: locale),"size":23,"weight":"bold"
              }}],
              "content": [
                {
                  "type": "metric",
                  "props": {
                    "title":\(json: .previewSolved, locale: locale),
                    "value":126,"unit":\(json: .previewPuzzles, locale: locale)
                  },
                  "modifiers": [
                    {"type":"padding","props":{"value":12}},
                    {"type":"background","props":{"color":"teal"}},
                    {"type":"cornerRadius","props":{"value":14}}
                  ]
                },
                {
                  "type": "columnChart",
                  "props": {
                    "title": \(json: .previewDaily, locale: locale),
                    "values": [
                      {"label":\(json: .previewMonday, locale: locale),"value":12},
                      {"label":\(json: .previewTuesday, locale: locale),"value":18},
                      {"label":\(json: .previewWednesday, locale: locale),"value":15},
                      {"label":\(json: .previewThursday, locale: locale),"value":22},
                      {"label":\(json: .previewFriday, locale: locale),"value":14},
                      {"label":\(json: .previewSaturday, locale: locale),"value":25},
                      {"label":\(json: .previewSunday, locale: locale),"value":20}
                    ]
                  }
                }
              ],
              "footer": [{"type":"text","props":{"value":\(json: .previewWeekNote, locale: locale)}}]
            }
          }
        }
        """)
        .environment(\.locale, locale)
        .environment(\.colorScheme, .light)
    }

    #Preview(String(localized: .previewTactics), traits: .sizeThatFitsLayout, arguments: reportLocales) { locale in
        AgentUIReportPreview(json: """
        {
          "version": 1,
          "root": {
            "type": "card",
            "slots": {
              "header": [{"type":"text","props":{
                "value":\(json: .previewTacticsWeek, locale: locale),"size":23,"weight":"bold"
              }}],
              "content": [
                {
                  "type": "donutChart",
                  "props": {
                    "title": \(json: .previewAttempts, locale: locale),
                    "values": [
                      {"label":\(json: .previewUnaided, locale: locale),"value":68},
                      {"label":\(json: .previewHint, locale: locale),"value":20},
                      {"label":\(json: .previewErrors, locale: locale),"value":12}
                    ]
                  }
                },
                {"type":"divider","props":{}},
                {
                  "type": "barChart",
                  "props": {
                    "title": \(json: .previewTopics, locale: locale),
                    "values": [
                      {"label":\(json: .previewFork, locale: locale),"value":6},
                      {"label":\(json: .previewPin, locale: locale),"value":4},
                      {"label":\(json: .previewDoubleCheck, locale: locale),"value":2}
                    ]
                  }
                }
              ],
              "footer": [{"type":"text","props":{"value":\(json: .previewTacticsNote, locale: locale)}}]
            }
          }
        }
        """)
        .environment(\.locale, locale)
        .environment(\.colorScheme, .dark)
    }
#endif
