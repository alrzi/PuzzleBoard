// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AVFoundation
import DevicePermissionsAPI

struct IOSCameraPermission: CameraPermission {
    var status: PermissionStatus {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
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
        _ = await AVCaptureDevice.requestAccess(for: .video)
    }
}
