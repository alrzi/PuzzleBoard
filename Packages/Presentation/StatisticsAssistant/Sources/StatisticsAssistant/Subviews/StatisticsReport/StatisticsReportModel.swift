// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Observation

@Observable
final class StatisticsReportModel {
    typealias Message = StatisticsConversation.Message

    private(set) var messages: [Message] = []
    var selectedSeries: TrainingSeries?

    var pending: ArraySlice<Message> {
        guard let lastAnswered = messages.lastIndex(where: { $0.reply != nil }) else {
            return messages[...]
        }
        return messages[(lastAnswered + 1)...]
    }

    var activeID: Message.ID? {
        pending.first?.id
    }

    func submit(_ question: String) {
        messages.append(Message(question: question))
    }

    func removePending() {
        guard let index = pending.indices.first else {
            return
        }
        messages.remove(at: index)
    }

    func complete(_ id: Message.ID, with reply: StatisticsReply) -> String? {
        guard let index = pending.indices.first, messages[index].id == id else {
            return nil
        }
        messages[index].reply = reply.document
        return messages[index].question
    }

    func clear() {
        messages.removeAll()
        selectedSeries = nil
    }
}
