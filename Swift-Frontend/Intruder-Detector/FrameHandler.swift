import AVFoundation
import CoreImage
import UIKit // Import UIKit for UIImage and its PNG/JPEG representation

class FrameHandler: NSObject, ObservableObject {
    @Published var frame: CGImage?
    private var permissionGranted = true
    private let captureSession = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "sessionQueue")
    private let context = CIContext()

    // MARK: - Frame Counting and Upload Properties
    private var frameCount: Int = 0
    private let framesPerUpload: Int = 30 // Upload every 30th frame
    private let uploadQueue = DispatchQueue(label: "uploadQueue", qos: .background)
    private let flaskServerURL = URL(string: "http://172.20.10.6:5001/upload")! // **IMPORTANT: Update this to your Flask server's IP if not running locally**

    override init() {
        super.init()
        self.checkPermission()
        sessionQueue.async { [unowned self] in
            self.setupCaptureSession()
            self.captureSession.startRunning()
        }
    }

    // Existing permission and setup functions...
    func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            self.permissionGranted = true
        case .notDetermined:
            self.requestPermission()
        default:
            self.permissionGranted = false
        }
    }

    func requestPermission() {
        AVCaptureDevice.requestAccess(for: .video) { [unowned self] granted in
            self.permissionGranted = granted
        }
    }

    func setupCaptureSession() {
            let videoOutput = AVCaptureVideoDataOutput()
            
            guard permissionGranted else {
                print("Camera permission not granted.")
                return
            }
            guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                print("No video device found.")
                return
            }
            guard let videoDeviceInput = try? AVCaptureDeviceInput(device: videoDevice) else {
                print("Could not create video device input.")
                return
            }
            
            captureSession.beginConfiguration()
            captureSession.sessionPreset = .medium // Good balance of quality and performance
            print("Recording Capture")
            if captureSession.canAddInput(videoDeviceInput) {
                captureSession.addInput(videoDeviceInput)
            } else {
                print("Could not add video device input to capture session.")
                captureSession.commitConfiguration()
                return
            }

            videoOutput.videoSettings = [String(kCVPixelBufferPixelFormatTypeKey): NSNumber(value: kCVPixelFormatType_32BGRA)]
            
            videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "sampleBufferQueue"))
            videoOutput.alwaysDiscardsLateVideoFrames = true
            
            if captureSession.canAddOutput(videoOutput) {
                captureSession.addOutput(videoOutput)
            } else {
                print("Could not add video output to capture session.")
                captureSession.commitConfiguration()
                return
            }
            
            // --- FIX FOR iOS 17+ VIDEO ORIENTATION ---
            if let connection = videoOutput.connection(with: .video) {
                // A more explicit way to achieve standard portrait capture is:
                if connection.isVideoRotationAngleSupported(90) { // Check if 90 degrees rotation is supported for portrait
                     connection.videoRotationAngle = 90 // For device in portrait, this typically aligns the image correctly.
                }
               
            }
            // ------------------------------------------

            captureSession.commitConfiguration()
            
            print("Capture session setup complete.")
        }
    // MARK: - Image Upload Function
    private func uploadImage(_ image: UIImage) {
        print("Uploading Image")
        guard let imageData = image.pngData() else { // PNG is lossless, good for upload
            print("Failed to convert UIImage to PNG data.")
            return
        }

        var request = URLRequest(url: flaskServerURL)
        request.httpMethod = "POST"
        request.setValue("image/png", forHTTPHeaderField: "Content-Type") // Specify content type
        request.httpBody = imageData
        print("before URL")
        URLSession.shared.dataTask(with: request) { data, response, error in
            print("after Url")
            if let error = error {
                print("Image upload error: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 {
                    print("Image uploaded successfully!")
                    if let data = data, let responseString = String(data: data, encoding: .utf8) {
                        print("Server response: \(responseString)")
                    }
                } else {
                    print("Image upload failed with status code: \(httpResponse.statusCode)")
                    if let data = data, let responseString = String(data: data, encoding: .utf8) {
                        print("Server error response: \(responseString)")
                    }
                }
            }
        }.resume()
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension FrameHandler: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Increment frame count on the session queue to avoid race conditions
        sessionQueue.async { [unowned self] in
            self.frameCount += 1

            // Check if it's the 30th frame (or any desired Nth frame)
            if self.frameCount % self.framesPerUpload == 0 {
                if let uiImage = self.uiImageFromSampleBuffer(sampleBuffer: sampleBuffer) {
                    // Perform upload on a background queue to not block the video stream
                    self.uploadQueue.async { [unowned self] in
                        self.uploadImage(uiImage)
                    }
                }
            }
        }
        
        // Update the @Published frame on the main queue for UI
        DispatchQueue.main.async { [unowned self] in
            self.frame = self.cgImageFromSampleBuffer(sampleBuffer: sampleBuffer)
        }
    }

    // Helper to convert CMSampleBuffer to CGImage (for @Published frame)
    private func cgImageFromSampleBuffer(sampleBuffer: CMSampleBuffer) -> CGImage? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }
        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return cgImage
    }

    // Helper to convert CMSampleBuffer to UIImage (for upload)
    private func uiImageFromSampleBuffer(sampleBuffer: CMSampleBuffer) -> UIImage? {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return nil }
        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        // Adjust orientation if needed, depending on how your camera is set up
        let image = UIImage(ciImage: ciImage)
        return image
    }
}
