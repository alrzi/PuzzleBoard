// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import DevicePermissions
import VoiceDictation

enum QuestionComposerFactory {
    static func makeQuestionComposerModel() -> QuestionComposerModel {
        QuestionComposerModel(dictation: SpeechDictation(
            microphone: DevicePermissionsFactory.makeMicrophone(),
            speechRecognition: DevicePermissionsFactory.makeSpeechRecognition(),
        ))
    }
}
