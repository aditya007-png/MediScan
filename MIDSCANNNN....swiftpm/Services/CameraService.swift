@preconcurrency import AVFoundation
import CoreImage
import Combine

public enum ScanState {
    case scanning
    case detected
    case locked
}

@MainActor
class CameraService: NSObject, ObservableObject {
    @Published var session = AVCaptureSession()
    @Published var isAuthorized = false
    @Published var scanState: ScanState = .scanning
    
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "com.mediscan.sessionQueue")
    
    // We must hold a strong reference to the delegate because AVCaptureVideoDataOutput holds it weakly
    private var strongDelegate: AVCaptureVideoDataOutputSampleBufferDelegate?
    var sampleBufferDelegate: AVCaptureVideoDataOutputSampleBufferDelegate? {
        get { strongDelegate }
        set { strongDelegate = newValue }
    }
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] authorized in
                Task { @MainActor in
                    self?.isAuthorized = authorized
                    if authorized {
                        self?.setupSession()
                    }
                }
            }
        default:
            isAuthorized = false
        }
    }
    
    func setupSession() {
        nonisolated(unsafe) let localSession = self.session
        nonisolated(unsafe) let localVideoOutput = self.videoOutput
        nonisolated(unsafe) let localDelegate = self.sampleBufferDelegate
        
        sessionQueue.async {
            if localSession.isRunning { return }
            
            localSession.beginConfiguration()
            localSession.sessionPreset = .hd1920x1080 // Upgrade to HD
            
            localSession.inputs.forEach { localSession.removeInput($0) }
            localSession.outputs.forEach { localSession.removeOutput($0) }
            
            guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let videoDeviceInput = try? AVCaptureDeviceInput(device: videoDevice) else {
                localSession.commitConfiguration()
                return
            }
            
            // Initial configuration for focus and exposure
            do {
                try videoDevice.lockForConfiguration()
                if videoDevice.isFocusModeSupported(.continuousAutoFocus) {
                    videoDevice.focusMode = .continuousAutoFocus
                }
                if videoDevice.isExposureModeSupported(.continuousAutoExposure) {
                    videoDevice.exposureMode = .continuousAutoExposure
                }
                videoDevice.unlockForConfiguration()
            } catch {
                print("MediScan Debug: Could not configure device: \(error)")
            }
            
            if localSession.canAddInput(videoDeviceInput) {
                localSession.addInput(videoDeviceInput)
            }
            
            if localSession.canAddOutput(localVideoOutput) {
                localSession.addOutput(localVideoOutput)
                localVideoOutput.alwaysDiscardsLateVideoFrames = true
                localVideoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA)]
                
                if let connection = localVideoOutput.connection(with: .video) {
                    if connection.isVideoOrientationSupported {
                        connection.videoOrientation = .portrait
                    }
                }
                
                if let delegate = localDelegate {
                    localVideoOutput.setSampleBufferDelegate(delegate, queue: DispatchQueue(label: "com.mediscan.videoQueue"))
                }
            }
            
            localSession.commitConfiguration()
            localSession.startRunning()
        }
    }
    
    func lockFocus() {
        sessionQueue.async {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
            do {
                try device.lockForConfiguration()
                if device.isFocusModeSupported(.locked) {
                    device.focusMode = .locked
                }
                if device.isExposureModeSupported(.locked) {
                    device.exposureMode = .locked
                }
                device.unlockForConfiguration()
                print("MediScan Debug: Camera focus and exposure LOCKED.")
            } catch {
                print("MediScan Debug: Failed to lock focus: \(error)")
            }
        }
    }
    
    func resetFocus() {
        sessionQueue.async {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
            do {
                try device.lockForConfiguration()
                if device.isFocusModeSupported(.continuousAutoFocus) {
                    device.focusMode = .continuousAutoFocus
                }
                if device.isExposureModeSupported(.continuousAutoExposure) {
                    device.exposureMode = .continuousAutoExposure
                }
                device.unlockForConfiguration()
                print("MediScan Debug: Camera focus and exposure RESET to continuous.")
            } catch {
                print("MediScan Debug: Failed to reset focus: \(error)")
            }
        }
    }
    
    func stopSession() {
        nonisolated(unsafe) let localSession = self.session
        sessionQueue.async {
            if localSession.isRunning {
                localSession.stopRunning()
                print("MediScan Debug: Session stopped.")
            }
        }
    }
    
    func updateSampleBufferDelegate(_ delegate: AVCaptureVideoDataOutputSampleBufferDelegate?) {
        self.sampleBufferDelegate = delegate
        nonisolated(unsafe) let localVideoOutput = self.videoOutput
        nonisolated(unsafe) let localDelegate = delegate
        sessionQueue.async {
            localVideoOutput.setSampleBufferDelegate(localDelegate, queue: DispatchQueue(label: "com.mediscan.videoQueue"))
            print("MediScan Debug: Updated sample buffer delegate while session running: \(localDelegate != nil)")
        }
    }
}
