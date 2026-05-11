import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class CameraService {
  CameraController? controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      enableClassification: true,
      minFaceSize: 0.15,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  Future<void> initialize() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) throw Exception('No cameras found');

    debugPrint('DEBUG: Found ${_cameras.length} cameras');
    for (var i = 0; i < _cameras.length; i++) {
      debugPrint('DEBUG: Camera $i direction: ${_cameras[i].lensDirection}');
    }

    // Always use the back camera
    final CameraDescription selectedCamera = _cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () {
        debugPrint('DEBUG: No back camera found, falling back to first available');
        return _cameras.first;
      },
    );

    debugPrint('DEBUG: Selected camera direction: ${selectedCamera.lensDirection}');

    controller = CameraController(
      selectedCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    await controller!.initialize();
    _isInitialized = true;
  }

  /// Detect faces in the current camera frame
  Future<List<Face>> detectFacesInImage(XFile imageFile) async {
    final inputImage = InputImage.fromFilePath(imageFile.path);
    return await _faceDetector.processImage(inputImage);
  }

  Future<XFile?> takePicture() async {
    if (controller == null || !controller!.value.isInitialized) return null;
    if (controller!.value.isTakingPicture) return null;
    try {
      return await controller!.takePicture();
    } catch (e) {
      debugPrint('Error taking picture: $e');
      return null;
    }
  }

  void dispose() {
    _faceDetector.close();
    controller?.dispose();
    _isInitialized = false;
  }
}