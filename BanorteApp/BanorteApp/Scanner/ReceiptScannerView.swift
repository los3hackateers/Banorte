//
//  ReceiptScannerView.swift
//  BanorteApp
//
//  Created by Diego Saldaña on 25/10/25.
//

import SwiftUI
import AVFoundation
import Vision

struct ReceiptScannerView: View {
    @StateObject private var receiptStore = ReceiptStore()
    @State private var isScanning = false
    @State private var scannedText = ""
    @State private var extractedAmount: String?
    @State private var showResult = false
    @State private var currentReceipt: Receipt?
    
    var body: some View {
        VStack(spacing: 0) {
            if isScanning {
                CameraView(
                    onTextRecognized: { text in
                        scannedText = text
                        extractReceiptInfo(from: text)
                    }
                )
            } else {
                // Lista de recibos escaneados
                List(receiptStore.receipts) { receipt in
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Total: $\(receipt.totalAmount)")
                            .font(.headline)
                        if let company = receipt.company {
                            Text("Compañía: \(company)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        if let dueDate = receipt.dueDate {
                            Text("Vencimiento: \(dueDate)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Text("Escaneado: \(receipt.scannedDate, style: .date)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 4)
                }
            }
            
            // Botones de control
            HStack(spacing: 20) {
                Button(action: {
                    isScanning.toggle()
                }) {
                    HStack {
                        Image(systemName: isScanning ? "xmark.circle.fill" : "camera.fill")
                        Text(isScanning ? "Cancelar" : "Escanear Recibo")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isScanning ? Color.red : Color.blue)
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showResult) {
            if let receipt = currentReceipt {
                ReceiptDetailView(receipt: receipt)
            }
        }
    }
    
    private func extractReceiptInfo(from text: String) {
        // Buscar el total a pagar
        let patterns = [
            "TOTAL A PAGAR[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
            "TOTAL[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
            "TOTAL DEL MES[\\s:]+\\$?([0-9,]+(?:\\.[0-9]{2})?)",
            "\\$([0-9,]+(?:\\.[0-9]{2})?)[\\s]*\\(TRECIENTOS|PESOS"
        ]
        
        var amount: String?
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text) {
                amount = String(text[range])
                break
            }
        }
        
        // Buscar fecha de vencimiento
        var dueDate: String?
        let datePatterns = [
            "LIMITE DE PAGO[\\s:]+([0-9]{1,2}\\s+[A-Z]{3}\\s+[0-9]{2})",
            "VENCIMIENTO[\\s:]+([0-9]{1,2}/[A-Z]{3}/[0-9]{4})",
            "FECHA LIMITE[\\s:]+([0-9]{1,2}[A-Z]{3}[0-9]{2})"
        ]
        
        for pattern in datePatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text) {
                dueDate = String(text[range])
                break
            }
        }
        
        // Buscar número de servicio
        var serviceNumber: String?
        let servicePatterns = [
            "NO\\. DE SERVICIO[\\s:]+([0-9]+)",
            "NUMERO DE SERVICIO[\\s:]+([0-9]+)",
            "N\\.I\\.S\\.:[\\s]+([0-9-]+)"
        ]
        
        for pattern in servicePatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
               let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
               let range = Range(match.range(at: 1), in: text) {
                serviceNumber = String(text[range])
                break
            }
        }
        
        // Detectar compañía
        var company: String?
        if text.contains("CFE") || text.contains("Comisión Federal de Electricidad") {
            company = "CFE"
        } else if text.contains("NATURGY") {
            company = "Naturgy"
        } else if text.contains("SADM") || text.contains("Servicios de Agua") {
            company = "SADM"
        }
        
        if let amount = amount {
            let receipt = Receipt(
                totalAmount: amount,
                dueDate: dueDate,
                serviceNumber: serviceNumber,
                company: company,
                rawText: text
            )
            
            DispatchQueue.main.async {
                self.currentReceipt = receipt
                self.receiptStore.addReceipt(receipt)
                self.showResult = true
                self.isScanning = false
            }
        }
    }
}

// Vista de cámara con OCR
struct CameraView: UIViewRepresentable {
    var onTextRecognized: (String) -> Void
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let cameraView = CameraPreviewView(onTextRecognized: onTextRecognized)
        view.addSubview(cameraView)
        cameraView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            cameraView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cameraView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
}

class CameraPreviewView: UIView {
    private var captureSession: AVCaptureSession?
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private let textRecognizer = VNRecognizeTextRequest()
    var onTextRecognized: (String) -> Void
    
    init(onTextRecognized: @escaping (String) -> Void) {
        self.onTextRecognized = onTextRecognized
        super.init(frame: .zero)
        setupCamera()
        setupTextRecognition()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupCamera() {
        let captureSession = AVCaptureSession()
        captureSession.sessionPreset = .high
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            captureSession.addInput(videoInput)
        } catch {
            print("Error setting up camera: \(error)")
            return
        }
        
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "videoQueue"))
        captureSession.addOutput(videoOutput)
        
        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.startRunning()
        }
        
        self.captureSession = captureSession
        
        let videoPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        videoPreviewLayer.videoGravity = .resizeAspectFill
        self.layer.addSublayer(videoPreviewLayer)
        self.videoPreviewLayer = videoPreviewLayer
    }
    
    private func setupTextRecognition() {
        textRecognizer.recognitionLevel = .accurate
        textRecognizer.usesLanguageCorrection = false
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        videoPreviewLayer?.frame = bounds
    }
}

extension CameraPreviewView: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation] else { return }
            
            var recognizedText = ""
            for observation in observations {
                guard let topCandidate = observation.topCandidates(1).first else { continue }
                recognizedText += topCandidate.string + "\n"
            }
            
            if !recognizedText.isEmpty {
                DispatchQueue.main.async {
                    self?.onTextRecognized(recognizedText)
                }
            }
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }
}

// Vista de detalle del recibo
struct ReceiptDetailView: View {
    let receipt: Receipt
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Recibo Escaneado")
                    .font(.title2)
                    .bold()
                
                Divider()
                
                InfoRow(label: "Total a Pagar", value: "$\(receipt.totalAmount)")
                
                if let company = receipt.company {
                    InfoRow(label: "Compañía", value: company)
                }
                
                if let dueDate = receipt.dueDate {
                    InfoRow(label: "Fecha de Vencimiento", value: dueDate)
                }
                
                if let serviceNumber = receipt.serviceNumber {
                    InfoRow(label: "Número de Servicio", value: serviceNumber)
                }
                
                Spacer()
                
                Button("Guardar") {
                    dismiss()
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .bold()
        }
    }
}

#Preview {
    ReceiptScannerView()
}

