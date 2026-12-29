// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import DevicePermissionsAPI

final class PermissionStub: MicrophonePermission, SpeechRecognitionPermission {
    private(set) var status: PermissionStatus
    private(set) var requests = 0
    var answer: PermissionStatus = .denied
    var onRequest: (() async -> Void)?

    init(_ status: PermissionStatus) {
        self.status = status
    }

    func request() async {
        requests += 1
        await onRequest?()
        status = answer
    }
}
