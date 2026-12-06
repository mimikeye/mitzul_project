
import Flutter
import UIKit
import MLKitVision
import MLKitTextRecognitionKorean

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "mitzul/korean_ocr",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )

    channel.setMethodCallHandler { call, result in

      guard call.method == "recognizeKoreanText" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard
        let arguments = call.arguments as? [String: Any],
        let imagePath = arguments["imagePath"] as? String
      else {
        result(FlutterError(
          code: "INVALID_ARGUMENT",
          message: "이미지 경로가 전달되지 않았습니다.",
          details: nil
        ))
        return
      }

      guard let image = UIImage(contentsOfFile: imagePath) else {
        result(FlutterError(
          code: "IMAGE_LOAD_ERROR",
          message: "이미지를 불러올 수 없습니다.",
          details: nil
        ))
        return
      }

      let visionImage = VisionImage(image: image)
      visionImage.orientation = image.imageOrientation

      let options = KoreanTextRecognizerOptions()
      let recognizer = TextRecognizer.textRecognizer(options: options)

      recognizer.process(visionImage) { recognizedText, error in

        if let error = error {
          DispatchQueue.main.async {
            result(FlutterError(
              code: "OCR_ERROR",
              message: error.localizedDescription,
              details: nil
            ))
          }
          return
        }

        DispatchQueue.main.async {
          result(recognizedText?.text ?? "")
        }
      }
    }
  }
}
