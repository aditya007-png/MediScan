import Foundation
import CoreML
import Vision
import CoreImage

public final class MedicineStripDetector: @unchecked Sendable {
    static let shared = MedicineStripDetector()
    
    // CoreML model for strip detection
    private var detectionModel: VNCoreMLModel?
    
    init() {
        setupModel()
    }
    
    private func setupModel() {
        // Attempt to load the model, fallback gracefully if not found
        if let modelURL = Bundle.main.url(forResource: "MedicineStripDetector", withExtension: "mlmodelc") {
            do {
                let model = try VNCoreMLModel(for: MLModel(contentsOf: modelURL))
                self.detectionModel = model
                print("MediScan Debug: MedicineStripDetector CoreML model loaded.")
            } catch {
                print("MediScan Debug: Failed to load CoreML model: \(error)")
            }
        } else {
            print("MediScan Debug: MedicineStripDetector.mlmodelc not found in bundle. Using fallback OCR.")
        }
    }
    
    func detectAndProcess(pixelBuffer: CVPixelBuffer, completion: @escaping (String?, String?, String?) -> Void) {
        // Step 1: Detect Rectangles (The medicine strip)
        let rectRequest = VNDetectRectanglesRequest { request, error in
            guard let results = request.results as? [VNRectangleObservation],
                  let bestStrip = results.max(by: { $0.boundingBox.height * $0.boundingBox.width < $1.boundingBox.height * $1.boundingBox.width }) else {
                // FALLBACK: If no rectangle found, process the center crop
                self.processCenterCrop(pixelBuffer: pixelBuffer, completion: completion)
                return
            }
            
            self.processDetectedRectangle(bestStrip, in: pixelBuffer, completion: completion)
        }
        
        rectRequest.minimumAspectRatio = 0.2
        rectRequest.maximumObservations = 1
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        do {
            try handler.perform([rectRequest])
        } catch {
            self.processCenterCrop(pixelBuffer: pixelBuffer, completion: completion)
        }
    }
    
    private func processDetectedRectangle(_ rect: VNRectangleObservation, in pixelBuffer: CVPixelBuffer, completion: @escaping (String?, String?, String?) -> Void) {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let width = CGFloat(CVPixelBufferGetWidth(pixelBuffer))
        let height = CGFloat(CVPixelBufferGetHeight(pixelBuffer))
        
        let imageRect = VNImageRectForNormalizedRect(rect.boundingBox, Int(width), Int(height))
        let croppedImage = ciImage.cropped(to: imageRect)
        
        // Step 2: Preprocessing
        let processedImage = preprocessImage(croppedImage)
        
        let context = CIContext()
        if let cgImage = context.createCGImage(processedImage, from: processedImage.extent) {
            runOCR(on: cgImage, completion: completion)
        } else {
            completion(nil, nil, nil)
        }
    }
    
    private func processCenterCrop(pixelBuffer: CVPixelBuffer, completion: @escaping (String?, String?, String?) -> Void) {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let width = CGFloat(CVPixelBufferGetWidth(pixelBuffer))
        let height = CGFloat(CVPixelBufferGetHeight(pixelBuffer))
        
        // Crop center 60%
        let centerRect = CGRect(x: width * 0.2, y: height * 0.2, width: width * 0.6, height: height * 0.6)
        let croppedImage = ciImage.cropped(to: centerRect)
        
        let processedImage = preprocessImage(croppedImage)
        
        let context = CIContext()
        if let cgImage = context.createCGImage(processedImage, from: processedImage.extent) {
            runOCR(on: cgImage, completion: completion)
        } else {
            completion(nil, nil, nil)
        }
    }
    
    private func preprocessImage(_ image: CIImage) -> CIImage {
        // Grayscale + Contrast Enhancement
        return image
            .applyingFilter("CIColorControls", parameters: [
                kCIInputSaturationKey: 0.0,
                kCIInputContrastKey: 1.25,
                kCIInputBrightnessKey: 0.05
            ])
            .applyingFilter("CIExposureAdjust", parameters: [
                kCIInputEVKey: 0.5
            ])
    }
    
    private func runOCR(on image: CGImage, completion: @escaping (String?, String?, String?) -> Void) {
        let requestHandler = VNImageRequestHandler(cgImage: image, orientation: .up, options: [:])
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(nil, nil, nil)
                return
            }
            
            // Collect all segments for smarter filtering later
            let lines = observations.compactMap { $0.topCandidates(1).first?.string }
            let fullText = lines.joined(separator: "\n")
            
            // Use refined extraction logic
            let dates = MedicineDateExtractor.extractDates(from: fullText)
            completion(fullText, dates.mfg, dates.exp)
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.minimumTextHeight = 0.015 // Target smaller font sizes
        
        do {
            try requestHandler.perform([request])
        } catch {
            completion(nil, nil, nil)
        }
    }
}
