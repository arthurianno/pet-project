import Foundation

enum ScannerError: Error, LocalizedError {
    case cameraUnavailable
    case permissionDenied
    case cannotAddInput
    case cannotAddOutput

    var errorDescription: String? {
        switch self {
        case .cameraUnavailable:
            return "Camera is unavailable on this device."
        case .permissionDenied:
            return "Camera permission denied. Enable it in Settings."
        case .cannotAddInput:
            return "Cannot add camera input."
        case .cannotAddOutput:
            return "Cannot add metadata output."
        }
    }
}
