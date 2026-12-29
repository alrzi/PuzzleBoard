// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AVFAudio
import DevicePermissionsAPI

struct IOSMicrophonePermission: MicrophonePermission {
    var status: PermissionStatus {
        switch AVAudioApplication.shared.recordPermission {
        case .undetermined: .notDetermined
        case .granted: .granted
        case .denied: .denied
        @unknown default: .unavailable
        }
    }

    func request() async {
        guard status == .notDetermined, !Task.isCancelled else {
            return
        }
        _ = await AVAudioApplication.requestRecordPermission()
    }
}
