// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import DevicePermissionsAPI
import Speech

struct IOSSpeechRecognitionPermission: SpeechRecognitionPermission {
    var status: PermissionStatus {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .notDetermined: .notDetermined
        case .authorized: .granted
        case .denied: .denied
        case .restricted: .restricted
        @unknown default: .unavailable
        }
    }

    func request() async {
        guard status == .notDetermined, !Task.isCancelled else {
            return
        }
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { @Sendable _ in
                continuation.resume()
            }
        }
    }
}
