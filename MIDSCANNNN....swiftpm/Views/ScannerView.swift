import SwiftUI
import AVFoundation
import Vision
import CoreHaptics

struct ScannerView: View {
    @StateObject private var cameraService = CameraService()
    @State private var recognizedText = ""
    @State private var identifiedMedicine: MedicineDBItem?
    @State private var selectedMedicine: MedicineDBItem?
    @State private var scanAnimation = false
    @State private var showFlash = false
    @State private var showShutter = false
    @State private var showNoMatchAlert = false
    @State private var matchingConfidence: Float = 0
    @State private var showSuggestion = false
    @State private var suggestedMatch: MedicineDBItem? = nil
    
    // Scanned dates
    @State private var scannedMFG: String?
    @State private var scannedEXP: String?
    
    var body: some View {
        ZStack {
            if cameraService.isAuthorized {
                CameraPreview(session: cameraService.session)
                    .edgesIgnoringSafeArea(.all)
                    .onAppear {
                        let delegate = ScannerDelegate(isLocked: { [weak cameraService] in
                            return cameraService?.scanState == .locked
                        }) { (text: String, mfg: String?, exp: String?) in
                            Task { @MainActor in
                                self.processRecognizedText(text, mfg: mfg, exp: exp)
                            }
                        }
                        cameraService.sampleBufferDelegate = delegate
                        cameraService.setupSession()
                        cameraService.updateSampleBufferDelegate(delegate)
                    }
                    .onDisappear {
                        cameraService.stopSession()
                    }
            } else {
                Color.black.edgesIgnoringSafeArea(.all)
                VStack {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                    Text("Camera Access Required")
                        .foregroundColor(.white)
                        .padding()
                }
            }
            
            // Camera Flash Effect
            if showFlash {
                Color.white
                    .edgesIgnoringSafeArea(.all)
                    .zIndex(10)
                    .allowsHitTesting(false)
            }
            
            // Shimmer Overlay
            PurpleShimmerOverlay()
                .zIndex(1)
                .allowsHitTesting(false)
                .opacity(cameraService.scanState == .locked ? 0 : 1)
            
            // Background Blur on Lock
            if cameraService.scanState == .locked {
                BlurView(style: .systemThinMaterialDark)
                    .edgesIgnoringSafeArea(.all)
                    .transition(.opacity)
                    .zIndex(2)
            }
            
            // Camera Shutter Animation
            if showShutter {
                Color.black
                    .edgesIgnoringSafeArea(.all)
                    .zIndex(50)
                    .allowsHitTesting(false)
            }
            
            // UI Layers
            VStack {
                // Top Banner
                HStack {
                    Spacer()
                    VStack {
                        Text("Point at Medicine Name")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.black.opacity(0.5)))
                    Spacer()
                }
                .padding(.top, 60)
                
                Spacer()
                
                // Match Card Section
                ZStack {
                    if let med = identifiedMedicine {
                        MedicinePopCard(medicine: med, confidence: matchingConfidence, isLocked: cameraService.scanState == .locked) {
                            selectedMedicine = med
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else if showSuggestion, let suggested = suggestedMatch {
                         SuggestionCard(medicine: suggested) {
                             self.identifiedMedicine = suggested
                             self.selectedMedicine = suggested
                         }
                         .transition(.scale.combined(with: .opacity))
                    } else if !recognizedText.isEmpty && matchingConfidence < 0.6 {
                         ScannerStatusBadge(text: "Adjust lighting and retry", color: Theme.error)
                            .transition(.scale)
                    }
                }
                .frame(height: 120)
                .padding(.bottom, 10)
                
                // Shutter Button Section
                VStack(spacing: 15) {
                    if cameraService.scanState == .locked {
                        Button(action: {
                            withAnimation {
                                cameraService.resetFocus()
                                cameraService.scanState = .scanning
                                identifiedMedicine = nil
                                recognizedText = ""
                                scannedMFG = nil
                                scannedEXP = nil
                                matchingConfidence = 0
                            }
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Scan Again")
                            }
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 25)
                            .padding(.vertical, 12)
                            .background(Theme.primary)
                            .clipShape(Capsule())
                            .shadow(radius: 5)
                        }
                        .transition(.scale.combined(with: .opacity))
                    } else {
                        Button(action: {
                            performManualScan()
                        }) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white, lineWidth: 5)
                                    .frame(width: 85, height: 85)
                                
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                    .overlay(
                                        Image(systemName: identifiedMedicine != nil ? "checkmark" : "iris")
                                            .font(.system(size: 32, weight: .bold))
                                            .foregroundColor(identifiedMedicine != nil ? Theme.success : Theme.primary)
                                    )
                            }
                            .contentShape(Circle()) // Precise hit area
                        }
                        .scaleEffect(scanAnimation ? 0.85 : 1.0)
                        .shadow(color: .black.opacity(0.3), radius: 10)
                    }
                }
                .padding(.bottom, 40)
                .zIndex(100)
            }
            .zIndex(100) // Ensure the entire UI VStack is above overlays
        }
        .sheet(item: $selectedMedicine) { med in
            NavigationView {
                MedicineDBDetailView(medicine: med, scannedMFG: scannedMFG, scannedEXP: scannedEXP)
                    .navigationBarItems(trailing: Button("Done") {
                        selectedMedicine = nil
                    })
            }
        }
        .alert(isPresented: $showNoMatchAlert) {
            Alert(
                title: Text("Medicine Not Found"),
                message: Text("We couldn't identify a medicine matching '\(recognizedText)'. Please try again with a clearer view."),
                dismissButton: .default(Text("OK"))
            )
        }
    }
    
    @State private var lastUpdate = Date()
    
    @MainActor
    private func findMatch(in text: String) -> (match: MedicineDBItem?, confidence: Float) {
        let database = DataManager.shared.medicineDatabase
        return FuzzyMatchUtility.findBestMatch(for: text, in: database)
    }
    
    private func processRecognizedText(_ text: String, mfg: String? = nil, exp: String? = nil) {
        // PERMANENT LOCK: If locked, cease all processing immediately
        if cameraService.scanState == .locked { return }
        
        // Increased debounce (0.5s) to save power and improve stability
        guard Date().timeIntervalSince(lastUpdate) > 0.5 else { return }
        
        // Log recognized text for debugging
        print("MediScan Debug: Recognized Text -> \(text)")
        if let m = mfg { print("MediScan Debug: Detected MFG -> \(m)") }
        if let e = exp { print("MediScan Debug: Detected EXP -> \(e)") }
        
        // Perform matching on MainActor since it accesses DataManager.shared
        Task { @MainActor in
            let result = self.findMatch(in: text)
            
            self.lastUpdate = Date()
            self.recognizedText = text
            self.scannedMFG = mfg
            self.scannedEXP = exp
            
            // Locking logic: If high confidence medicine + both dates
            let hasBothDates = (mfg != nil && exp != nil)
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                if result.confidence >= 0.8 {
                    self.identifiedMedicine = result.match
                    self.showSuggestion = false
                    self.matchingConfidence = result.confidence
                    
                    // Permanent Lock Requirement
                    if hasBothDates {
                        self.cameraService.scanState = .locked
                        // Clear recognizedText to hide the banner subtext
                        self.recognizedText = "" 
                        
                        if let med = result.match {
                            MedicineDataManager.shared.saveScan(
                                medicineName: med.genericName,
                                mfgDate: mfg,
                                expDate: exp,
                                confidence: result.confidence,
                                rawText: text
                            )
                        }
                        
                        cameraService.lockFocus()
                        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                    } else {
                        self.cameraService.scanState = .detected
                    }
                } else if result.confidence >= 0.6 {
                    self.identifiedMedicine = nil
                    self.suggestedMatch = result.match
                    self.showSuggestion = true
                    self.matchingConfidence = result.confidence
                } else {
                    self.identifiedMedicine = nil
                    self.showSuggestion = false
                    self.matchingConfidence = result.confidence
                }
            }
            
            // Haptic feedback for high confidence match (non-locking)
            if result.confidence >= 0.8, self.identifiedMedicine?.id != result.match?.id, cameraService.scanState != .locked {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }
    
    private func performManualScan() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        
        withAnimation(.easeInOut(duration: 0.05)) {
            showShutter = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.15)) {
                showShutter = false
            }
        }
        
        // Use a very brief flash overlay as well for a "pop" effect
        withAnimation(.easeInOut(duration: 0.05)) {
            showFlash = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeInOut(duration: 0.15)) {
                showFlash = false
            }
        }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            scanAnimation = true
        }
        
        // Use a slight delay to let flash/animation finish, then check match synchronously
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            scanAnimation = false
            
            if self.recognizedText.isEmpty {
                // Show feedback if no text has been detected yet
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                self.showNoMatchAlert = true
                return
            }
            
            let result = self.findMatch(in: self.recognizedText)
            
            if result.confidence >= 0.8 {
                // Re-extract dates just in case they were updated in the last tick
                let dates = MedicineDateExtractor.extractDates(from: self.recognizedText)
                self.scannedMFG = dates.mfg
                self.scannedEXP = dates.exp
                
                self.identifiedMedicine = result.match
                self.selectedMedicine = result.match
            } else {
                self.showNoMatchAlert = true
            }
        }
    }
}

struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

// MARK: - Scanner Delegate
class ScannerDelegate: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let onTextRecognized: @Sendable (String, String?, String?) -> Void
    private let isLocked: @Sendable () -> Bool
    
    init(isLocked: @escaping @Sendable () -> Bool, onTextRecognized: @escaping @Sendable (String, String?, String?) -> Void) {
        self.isLocked = isLocked
        self.onTextRecognized = onTextRecognized
    }
    
    private var frameCount = 0
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Hard Stop: If locked, don't even process the frame
        if isLocked() { return }
        
        frameCount += 1
        if frameCount % 30 == 0 {
            print("MediScan Debug: Received 30 frames (Total: \(frameCount))")
        }
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        // Pass to detector on current background thread to avoid actor hop overhead
        MedicineStripDetector.shared.detectAndProcess(pixelBuffer: pixelBuffer) { [callback = self.onTextRecognized] (recognizedText: String?, mfg: String?, exp: String?) in
            if let text = recognizedText, !text.isEmpty {
                print("MediScan Debug: Detector returned text: \(text)")
                callback(text, mfg, exp)
            }
        }
    }
}

// MARK: - Overlay Effects
struct PurpleShimmerOverlay: View {
    @State private var startPoint = UnitPoint(x: -1, y: -1)
    @State private var endPoint = UnitPoint(x: 0, y: 0)
    
    var body: some View {
        LinearGradient(
            colors: [
                .clear,
                Color.purple.opacity(0.1),
                Color.purple.opacity(0.3),
                Color.purple.opacity(0.1),
                .clear
            ],
            startPoint: startPoint,
            endPoint: endPoint
        )
        .edgesIgnoringSafeArea(.all)
        .onAppear {
            withAnimation(Animation.linear(duration: 4).repeatForever(autoreverses: false)) {
                startPoint = UnitPoint(x: 1, y: 1)
                endPoint = UnitPoint(x: 2, y: 2)
            }
        }
    }
}

struct ScannerStatusBadge: View {
    let text: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: "info.circle.fill")
            Text(text)
        }
        .font(.subheadline)
        .fontWeight(.semibold)
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(color.opacity(0.8))
        .clipShape(Capsule())
    }
}

struct SuggestionCard: View {
    let medicine: MedicineDBItem
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text("Did you mean?")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.8))
                
                HStack {
                    Image(medicine.inferredImageName)
                        .resizable()
                        .frame(width: 30, height: 30)
                    Text(medicine.genericName)
                        .font(.headline)
                }
                .foregroundColor(.white)
            }
            .padding(.horizontal, 25)
            .padding(.vertical, 15)
            .background(Color.blue.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .shadow(radius: 5)
        }
    }
}

struct MedicinePopCard: View {
    let medicine: MedicineDBItem
    let confidence: Float
    var isLocked: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(medicine.inferredImageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .cornerRadius(8)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(isLocked ? "SCAN SUCCESSFUL" : "MATCH FOUND")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(isLocked ? .purple : Theme.secondary)
                        
                        Text("\(Int(confidence * 100))%")
                            .font(.system(size: 8, weight: .bold))
                            .padding(2)
                            .background((isLocked ? Color.purple : Theme.secondary).opacity(0.1))
                            .cornerRadius(4)
                    }
                    
                    Text(medicine.genericName)
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(medicine.category)
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.textSecondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isLocked ? Color.purple.opacity(0.5) : Color.clear, lineWidth: 2)
            )
            .shadow(color: isLocked ? .purple.opacity(0.3) : .black.opacity(0.1), radius: 10)
            .padding(.horizontal, 25)
        }
    }
}


