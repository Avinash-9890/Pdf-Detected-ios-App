//
//  ContentView.swift
//  pdftextdetected
//
//  Created by C-DAC on 02/04/26.
//

/*
import SwiftUI
import Vision
import PDFKit
import PhotosUI
import UniformTypeIdentifiers

// MARK: - Scanner Logic
class FileScanner {
    
    // OCR for Images
    func scanImage(_ image: UIImage, completion: @escaping (String) -> Void) {
        guard let cgImage = image.cgImage else { return }
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
            completion(text)
        }
        request.recognitionLevel = .accurate
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
    }
    
    // PDF Parsing
    func scanPDF(_ url: URL) -> String {
        guard let pdfDoc = PDFDocument(url: url) else { return "" }
        var extractedText = ""
        for i in 0..<pdfDoc.pageCount {
            if let page = pdfDoc.page(at: i) {
                extractedText += page.string ?? ""
            }
        }
        return extractedText
    }
    
    // Regex Detection
    func detectSensitivePatterns(in text: String) -> [String] {
        var riskyMatches: [String] = []
        
        let patterns = [
            "\\b[A-Za-z0-9!@#$%^&*]{8,}\\b", // password-like
            "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}", // email
            "\\b\\d{13,16}\\b" // credit card numbers
        ]
        
        for pattern in patterns {
            let regex = try! NSRegularExpression(pattern: pattern)
            let range = NSRange(text.startIndex..., in: text)
            let matches = regex.matches(in: text, range: range)
            for match in matches {
                if let r = Range(match.range, in: text) {
                    riskyMatches.append(String(text[r]))
                }
            }
        }
        return riskyMatches
    }
    
    func generateRiskReport(from text: String) -> String {
        let riskyItems = detectSensitivePatterns(in: text)
        if riskyItems.isEmpty {
            return "✅ No sensitive information detected."
        } else {
            return "⚠️ Sensitive items found: \(riskyItems.joined(separator: ", "))"
        }
    }
}

// MARK: - Photo Picker
struct PhotoPickerView: UIViewControllerRepresentable {
    var completion: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(completion: completion)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        var completion: (UIImage) -> Void
        init(completion: @escaping (UIImage) -> Void) {
            self.completion = completion
        }
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            if let item = results.first?.itemProvider, item.canLoadObject(ofClass: UIImage.self) {
                item.loadObject(ofClass: UIImage.self) { image, _ in
                    if let uiImage = image as? UIImage {
                        DispatchQueue.main.async {
                            self.completion(uiImage)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Document Picker
struct DocumentPickerView: UIViewControllerRepresentable {
    var completion: (URL) -> Void
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf])
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(completion: completion)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        var completion: (URL) -> Void
        init(completion: @escaping (URL) -> Void) {
            self.completion = completion
        }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first {
                completion(url)
            }
        }
    }
}

// MARK: - SwiftUI ContentView
struct ContentView: View {
    @State private var showPhotoPicker = false
    @State private var showDocPicker = false
    @State private var report: String = ""
    
    let scanner = FileScanner()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("📂 Secure File Scanner")
                .font(.title)
            
            Button("Pick Photo to Scan") {
                showPhotoPicker = true
            }
            .sheet(isPresented: $showPhotoPicker) {
                PhotoPickerView { image in
                    scanner.scanImage(image) { text in
                        report = scanner.generateRiskReport(from: text)
                    }
                }
            }
            
            Button("Pick PDF to Scan") {
                showDocPicker = true
            }
            .sheet(isPresented: $showDocPicker) {
                DocumentPickerView { url in
                    let text = scanner.scanPDF(url)
                    report = scanner.generateRiskReport(from: text)
                }
            }
            
            Text(report)
                .padding()
                .foregroundColor(.blue)
        }
        .padding()
    }
}

*/



/*
import SwiftUI
import Photos
import Vision
internal import Combine

class LibraryScanner: ObservableObject {
    @Published var report: String = ""
    private var riskyPhotos: [String] = []
    
    // OCR for each image
    func scanImage(_ image: UIImage) -> String {
        guard let cgImage = image.cgImage else { return "" }
        var extractedText = ""
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            extractedText = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
        }
        request.recognitionLevel = .accurate
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
        
        return extractedText
    }
    
    // Regex detection
    func detectSensitivePatterns(in text: String) -> [String] {
        var riskyMatches: [String] = []
        let patterns = [
            "\\b[A-Za-z0-9!@#$%^&*]{8,}\\b", // password-like
            "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}", // email
            "\\b\\d{13,16}\\b" // credit card numbers
        ]
        
        for pattern in patterns {
            let regex = try! NSRegularExpression(pattern: pattern)
            let range = NSRange(text.startIndex..., in: text)
            let matches = regex.matches(in: text, range: range)
            for match in matches {
                if let r = Range(match.range, in: text) {
                    riskyMatches.append(String(text[r]))
                }
            }
        }
        return riskyMatches
    }
    
    // Scan all photos in library
    func scanAllPhotos() {
        riskyPhotos.removeAll()
        
        let assets = PHAsset.fetchAssets(with: .image, options: nil)
        let manager = PHImageManager.default()
        
        assets.enumerateObjects { asset, _, _ in
            let options = PHImageRequestOptions()
            options.isSynchronous = true
            options.deliveryMode = .highQualityFormat
            
            manager.requestImageData(for: asset, options: options) { data, _, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    let text = self.scanImage(image)
                    let riskyItems = self.detectSensitivePatterns(in: text)
                    if !riskyItems.isEmpty {
                        self.riskyPhotos.append("Photo \(asset.localIdentifier) → \(riskyItems.joined(separator: ", "))")
                    }
                }
            }
        }
        
        DispatchQueue.main.async {
            if self.riskyPhotos.isEmpty {
                self.report = "✅ No sensitive info found in library."
            } else {
                self.report = "⚠️ Sensitive info found in photos:\n" + self.riskyPhotos.joined(separator: "\n")
            }
        }
    }
}

struct ContentView: View {
    @StateObject var scanner = LibraryScanner()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("📸 Full Library Scanner")
                .font(.title)
            
            Button("Scan All Photos") {
                PHPhotoLibrary.requestAuthorization { status in
                    if status == .authorized {
                        scanner.scanAllPhotos()
                    } else {
                        scanner.report = " Permission denied. Please allow full photo access."
                    }
                }
            }
            
            ScrollView {
                Text(scanner.report)
                    .padding()
                    .foregroundColor(.blue)
            }
        }
        .padding()
    }
}

*/



/*
import SwiftUI
import Photos
import Vision
internal import Combine

struct RiskyScreenshot: Identifiable {
    let id = UUID()
    let thumbnail: UIImage
    let riskyItems: [String]
}

class ScreenshotScanner: ObservableObject {
    @Published var riskyScreenshots: [RiskyScreenshot] = []
    @Published var progress: Double = 0.0
    @Published var isScanning: Bool = false
    
    // OCR
    func scanImage(_ image: UIImage) -> String {
        guard let cgImage = image.cgImage else { return "" }
        var extractedText = ""
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            extractedText = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
        }
        request.recognitionLevel = .accurate
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
        
        return extractedText
    }
    
    // Regex detection (password-like strings)
    func detectPasswords(in text: String) -> [String] {
        var riskyMatches: [String] = []
        let passwordRegex = try! NSRegularExpression(
            pattern: "(?=.*[A-Z])(?=.*[a-z])(?=.*\\d)(?=.*[!@#$%^&*]).{8,}"
        )
        let range = NSRange(text.startIndex..., in: text)
        let matches = passwordRegex.matches(in: text, range: range)
        
        for match in matches {
            if let r = Range(match.range, in: text) {
                let candidate = String(text[r])
                // Ignore common safe words
                if !["Screenshot", "Document", "MeetingNotes"].contains(candidate) {
                    riskyMatches.append(candidate)
                }
            }
        }
        return riskyMatches
    }

    // Scan all screenshots
    func scanScreenshots() {
        DispatchQueue.main.async {
            self.riskyScreenshots.removeAll()
            self.progress = 0.0
            self.isScanning = true
        }
        
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaSubtype == %d", PHAssetMediaSubtype.photoScreenshot.rawValue)
        let assets = PHAsset.fetchAssets(with: .image, options: options)
        
        let manager = PHImageManager.default()
        let total = assets.count
        var processed = 0
        
        assets.enumerateObjects { asset, _, _ in
            let reqOptions = PHImageRequestOptions()
            reqOptions.isSynchronous = true
            reqOptions.deliveryMode = .fastFormat
            
            manager.requestImage(for: asset,
                                 targetSize: CGSize(width: 200, height: 200),
                                 contentMode: .aspectFill,
                                 options: reqOptions) { image, _ in
                if let image = image {
                    let text = self.scanImage(image)
                    let riskyItems = self.detectPasswords(in: text)
                    if !riskyItems.isEmpty {
                        DispatchQueue.main.async {
                            self.riskyScreenshots.append(RiskyScreenshot(thumbnail: image, riskyItems: riskyItems))
                        }
                    }
                }
                processed += 1
                DispatchQueue.main.async {
                    self.progress = Double(processed) / Double(total)
                    if processed == total {
                        self.isScanning = false
                    }
                }
            }
        }
    }
}

struct ContentView: View {
    @StateObject var scanner = ScreenshotScanner()
    
    var body: some View {
        VStack {
            Button(" Scan Screenshots for Passwords") {
                PHPhotoLibrary.requestAuthorization { status in
                    if status == .authorized {
                        scanner.scanScreenshots()
                    } else {
                        DispatchQueue.main.async {
                            scanner.isScanning = false
                        }
                    }
                }
            }
            .padding()
            
            if scanner.isScanning {
                VStack {
                    ProgressView(value: scanner.progress)
                        .progressViewStyle(LinearProgressViewStyle())
                        .padding()
                    Text("Scanning... \(Int(scanner.progress * 100))%")
                        .foregroundColor(.gray)
                }
            }
            
            if scanner.riskyScreenshots.isEmpty && !scanner.isScanning {
                Text(" No risky screenshots found.")
                    .padding()
            } else {
                ScrollView {
                    ForEach(scanner.riskyScreenshots) { screenshot in
                        VStack {
                            Image(uiImage: screenshot.thumbnail)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 200, height: 200)
                                .cornerRadius(8)
                            Text(" Password-like text: \(screenshot.riskyItems.joined(separator: ", "))")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        .padding()
                    }
                }
            }
        }
        .padding()
    }
}

*/


import SwiftUI
import Photos
import Vision
internal import Combine

struct RiskyPhoto: Identifiable {
    let id = UUID()
    let thumbnail: UIImage
    let riskyItems: [String]
}

class LibraryScanner: ObservableObject {
    @Published var riskyPhotos: [RiskyPhoto] = []
    @Published var progress: Double = 0.0
    @Published var isScanning: Bool = false
    
    // OCR
    func scanImage(_ image: UIImage) -> String {
        guard let cgImage = image.cgImage else { return "" }
        var extractedText = ""
        
        let request = VNRecognizeTextRequest { request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            extractedText = observations
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: " ")
        }
        
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["en-US"]
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        try? handler.perform([request])
        
        return extractedText
    }
    
    // Password detection
 
    
   /* func detectPasswords(in text: String) -> [String] {
        var riskyMatches: [String] = []
        
        let range = NSRange(text.startIndex..., in: text)
        
        //  STRICT: keyword + value must exist
        let regex = try! NSRegularExpression(
            pattern: "(?i)(password|passcode|pin|security code)\\s*[:=]?\\s*([A-Za-z0-9@#$%^&+=]{4,})"
        )
        
        let matches = regex.matches(in: text, range: range)
        
        for match in matches {
            if match.numberOfRanges > 2,
               let valueRange = Range(match.range(at: 2), in: text) {
                
                let value = String(text[valueRange])
                
                //  Ignore common UI phrases
                let lower = text.lowercased()
                if lower.contains("enter passcode") ||
                   lower.contains("set passcode") ||
                   lower.contains("required") {
                    continue
                }
                
                riskyMatches.append("Credential: \(value)")
            }
        }
        
        return riskyMatches
    }
    */
    
    
    
    
    
  /*  func detectPasswords(in text: String) -> [String] {
        var riskyMatches: [String] = []
        
        let regex = try! NSRegularExpression(
            pattern: "(?i)(password|passcode|pin)\\s*[:=]?\\s*(\\S+)"
        )
        
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)
        
        for match in matches {
            if match.numberOfRanges > 2,
               let valueRange = Range(match.range(at: 2), in: text) {
                
                let value = String(text[valueRange])
                let lowerValue = value.lowercased()
                
                //  Ignore boolean values
                if lowerValue == "true" || lowerValue == "false" {
                    continue
                }
                
                //  Ignore small random words
                if value.count < 4 {
                    continue
                }
                
                riskyMatches.append("Credential: \(value)")
            }
        }
        
        return riskyMatches
    }
    */
    
    func detectPasswords(in text: String) -> [String] {
        var riskyMatches: [String] = []
        
        let lowerText = text.lowercased()
        
        //  Ignore summary words (no actual value)
        if lowerText.contains("passwords;") ||
           lowerText.contains("email addresses") {
            return []
        }
        
        let regex = try! NSRegularExpression(
            pattern: "(?i)(password|passcode|pin)\\s*[:=]\\s*(\\S+)"
        )
        
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)
        
        for match in matches {
            if match.numberOfRanges > 2,
               let valueRange = Range(match.range(at: 2), in: text) {
                
                let value = String(text[valueRange])
                let lowerValue = value.lowercased()
                
                //  Ignore invalid values
                if lowerValue == "true" || lowerValue == "false" {
                    continue
                }
                
                if value.count < 4 {
                    continue
                }
                
                riskyMatches.append("Credential: \(value)")
            }
        }
        
        return riskyMatches
    }
    
    
    
    // Scan all photos (screenshots + normal)
    func scanAllPhotos() {
        DispatchQueue.main.async {
            self.riskyPhotos.removeAll()
            self.progress = 0.0
            self.isScanning = true
        }
        
        let assets = PHAsset.fetchAssets(with: .image, options: nil)
        let manager = PHImageManager.default()
        let total = assets.count
        var processed = 0
        
        assets.enumerateObjects { asset, _, _ in
            let reqOptions = PHImageRequestOptions()
            reqOptions.isSynchronous = true
           // reqOptions.deliveryMode = .fastFormat
           // reqOptions.isSynchronous = true
            reqOptions.deliveryMode = .highQualityFormat
            reqOptions.isNetworkAccessAllowed = true
            
            
            manager.requestImage(for: asset,
                                 targetSize: PHImageManagerMaximumSize,
                                 contentMode: .aspectFill,
                                 options: reqOptions) { image, _ in
                if let image = image {
                    let text = self.scanImage(image)
                    let riskyItems = self.detectPasswords(in: text)
                    
                    //  Debug logs
                    print("Scanning asset: \(asset.localIdentifier)")
                    print("Extracted text: \(text)")
                    print("Detected risky items: \(riskyItems)")
                    
                    if !riskyItems.isEmpty {
                        DispatchQueue.main.async {
                            self.riskyPhotos.append(RiskyPhoto(thumbnail: image, riskyItems: riskyItems))
                        }
                    }
                }
                processed += 1
                DispatchQueue.main.async {
                    self.progress = Double(processed) / Double(total)
                    if processed == total {
                        self.isScanning = false
                    }
                }
            }
        }
    }
}

struct ContentView: View {
    @StateObject var scanner = LibraryScanner()
    
    var body: some View {
        VStack {
            Button(" Scan All Photos & Screenshots") {
                PHPhotoLibrary.requestAuthorization { status in
                    if status == .authorized {
                        scanner.scanAllPhotos()
                    } else {
                        DispatchQueue.main.async {
                            scanner.isScanning = false
                        }
                    }
                }
            }
            .padding()
            
            if scanner.isScanning {
                VStack {
                    ProgressView(value: scanner.progress)
                        .progressViewStyle(LinearProgressViewStyle())
                        .padding()
                    Text("Scanning... \(Int(scanner.progress * 100))%")
                        .foregroundColor(.gray)
                }
            }
            
            if scanner.riskyPhotos.isEmpty && !scanner.isScanning {
                Text(" No risky photos found.")
                    .padding()
            } else {
                ScrollView {
                    ForEach(scanner.riskyPhotos) { photo in
                        VStack {
                            Image(uiImage: photo.thumbnail)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 200, height: 200)
                                .cornerRadius(8)
                            Text(" Password-like text: \(photo.riskyItems.joined(separator: ", "))")
                                .foregroundColor(.red)
                                .font(.caption)
                        }
                        .padding()
                    }
                }
            }
        }
        .padding()
    }
}
