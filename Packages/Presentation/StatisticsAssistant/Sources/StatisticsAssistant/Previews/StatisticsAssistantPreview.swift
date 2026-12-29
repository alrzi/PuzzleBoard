// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import BoardUI
    import Domain
    import LoggingAPI
    import SwiftUI
    import VoiceDictation

    private let previewPalette = BoardPalette(theme: .forest, accentOverride: nil)

    #Preview(String(localized: .previewConversation)) {
        @Previewable @State var chat = PreviewConversation.makeChat()
        @Previewable @State var prepared = false
        NavigationStack {
            if prepared {
                StatisticsAssistantView(viewModel: chat) { _ in }
            }
            else {
                ProgressView()
                    .task {
                        await chat.workStarted()
                        let questions: [LocalizedStringResource] = [.previewTimeQuestion, .previewMorningQuestion]
                        for question in questions {
                            chat.questionSubmitted(String(localized: question))
                            await chat.reportStarted()
                        }
                        prepared = true
                    }
            }
        }
        .tint(previewPalette.accent)
    }

    #Preview(String(localized: .previewCapabilities), traits: .sizeThatFitsLayout) {
        CapabilityList(examples: [
            ChartExample(chart: .columns, question: String(localized: .previewPiecesQuestion)),
            ChartExample(chart: .line, question: String(localized: .previewAccuracyQuestion)),
            ChartExample(chart: .donut, question: String(localized: .previewHintsQuestion)),
        ]).body
            .padding(16)
            .tint(previewPalette.accent)
    }

    #Preview(String(localized: .previewNewChat)) {
        @Previewable @State var chat = PreviewConversation.makeChat()
        NavigationStack {
            StatisticsAssistantView(viewModel: chat) { _ in }
        }
        .tint(previewPalette.accent)
    }

    #Preview(String(localized: .previewDictation), traits: .sizeThatFitsLayout) {
        @Previewable @FocusState var draftFocus: Bool
        @Previewable @State var draft = QuestionComposerModel(dictation: PreviewDictation())
        @Previewable @FocusState var recordingFocus: Bool
        @Previewable @State var recording = QuestionComposerModel(dictation: PreviewDictation())
        @Previewable @FocusState var pendingFocus: Bool
        @Previewable @State var pending = QuestionComposerModel(dictation: PreviewDictation())
        VStack(spacing: 20) {
            QuestionComposerView(
                model: draft,
                questionFocus: $draftFocus,
                onCancelReportTapped: nil,
            ) { _ in }
            QuestionComposerView(
                model: recording,
                questionFocus: $recordingFocus,
                onCancelReportTapped: nil,
            ) { _ in }
            QuestionComposerView(
                model: pending,
                questionFocus: $pendingFocus,
                onCancelReportTapped: {},
            ) { _ in }
        }
        .padding(20)
        .background(BoardPalette.background)
        .tint(previewPalette.accent)
        .onAppear {
            draft.question = String(localized: .previewCompare)
            recording.recordTapped()
        }
    }

    private nonisolated enum PreviewConversation {
        private static func response(_ request: StatisticsRequest) -> StatisticsResponse {
            let locale = Locale(identifier: request.language)
            let answer = request.history.count.isMultiple(of: 2) ? Self.chart(locale: locale) : Self
                .advice(locale: locale)
            return .report(Data(answer.utf8))
        }

        private static func chart(locale: Locale) -> String {
            """
            {"version":1,"root":{"type":"answer","props":{
              "headline":\(json: .previewBestTime, locale: locale),
              "detail":\(json: .previewBestDetail, locale: locale),
              "chart":{"kind":"columns","title":\(json: .previewPercent, locale: locale),"values":[
                {"label":"09:00","value":60},{"label":"12:00","value":70},
                {"label":"15:00","value":75},{"label":"18:00","value":85},{"label":"21:00","value":65}
              ]}
            }}}
            """
        }

        private static func advice(locale: Locale) -> String {
            """
            {"version":1,"root":{"type":"answer","props":{
              "headline":\(json: .previewAdvice, locale: locale),
              "detail":\(json: .previewAdviceDetail, locale: locale)
            }}}
            """
        }

        @MainActor
        static func makeChat() -> StatisticsAssistantViewModel {
            StatisticsAssistantViewModel(
                logger: PreviewLogger(),
                agent: PreviewDependencies.makeStatisticsAgent(report: response),
                initialInput: nil,
                practice: nil,
                replyCatalogResult: Result { try ReplyCatalog() },
                subviewsFactory: .init { QuestionComposerModel(dictation: PreviewDictation()) },
            )
        }
    }

    private final class PreviewDictation: VoiceDictating {
        private var finish: (() -> Void)?

        func start(
            onTranscript: @escaping @MainActor (String) -> Void,
            onAudioLevel: @escaping @MainActor (Float) -> Void,
            onFinish: @escaping @MainActor () -> Void,
            onError: @escaping @MainActor (Error) -> Void,
        ) async throws {
            finish = onFinish
            Task { @MainActor [weak self] in
                guard self?.finish != nil else {
                    return
                }
                onAudioLevel(0.8)
                onTranscript(String(localized: .previewVoice))
            }
        }

        func stop() {
            finish?()
            finish = nil
        }

        func cancel() {
            finish = nil
        }
    }

    private struct PreviewLogger: Logger {
        func write(_: LogEntry) {}
    }
#endif
