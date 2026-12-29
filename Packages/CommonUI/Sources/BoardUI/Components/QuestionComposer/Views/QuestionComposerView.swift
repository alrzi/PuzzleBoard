// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public struct QuestionComposerView: View {
    @Environment(\.scenePhase)
    private var scenePhase

    private let model: QuestionComposerModel
    private let questionFocus: FocusState<Bool>.Binding
    private let onCancelReportTapped: (() -> Void)?
    private let onSubmitted: (String) -> Void

    private var fieldAction: ComposerField.Action {
        if let onCancelReportTapped {
            return .stop(onCancelReportTapped)
        }
        guard model.canSend else {
            return .hidden
        }
        return .send {
            model.sendTapped(onSubmitted: onSubmitted)
            questionFocus.wrappedValue = false
        }
    }

    public init(
        model: QuestionComposerModel,
        questionFocus: FocusState<Bool>.Binding,
        onCancelReportTapped: (() -> Void)?,
        onSubmitted: @escaping (String) -> Void,
    ) {
        self.onSubmitted = onSubmitted
        self.model = model
        self.questionFocus = questionFocus
        self.onCancelReportTapped = onCancelReportTapped
    }

    public var body: some View {
        @Bindable var composer = model
        VStack(spacing: 8) {
            if case let .editing(message?) = composer.state {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Group {
                switch composer.state {
                case .editing:
                    ComposerField(
                        draft: $composer.question,
                        questionFocus: questionFocus,
                        action: fieldAction,
                        onRecordTapped: composer.recordTapped,
                    )

                case let .listening(level, transcript):
                    ComposerRecording(
                        transcript: transcript,
                        level: level,
                        onCancelTapped: composer.cancelTapped,
                        onStopTapped: composer.stopTapped,
                    )

                case .preparing, .finishing:
                    HStack {
                        Button(action: composer.cancelTapped) {
                            Label(.cancelVoice, systemImage: SystemSymbol.xmark.rawValue)
                                .imageScale(.small)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        ProgressView()
                        Text(composer.state.work == .start ? .preparingVoice : .finishingVoice)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 8)
                    }
                }
            }
            .modifier(QuestionComposerStyle(isHome: false))
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                composer.cancelTapped()
            }
        }
        .task(id: composer.state.work) { await composer.workStarted(onSubmitted: onSubmitted) }
    }
}
