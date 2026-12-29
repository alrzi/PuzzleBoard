// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import DevicePermissionsAPI

public enum DevicePermissionsFactory {
    public static func makeMicrophone() -> some MicrophonePermission {
        IOSMicrophonePermission()
    }

    public static func makeSpeechRecognition() -> some SpeechRecognitionPermission {
        IOSSpeechRecognitionPermission()
    }

    public static func makeCamera() -> some CameraPermission {
        IOSCameraPermission()
    }
}
