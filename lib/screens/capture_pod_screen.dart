import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:native_delivery/models/order_list_model.dart';
import 'package:native_delivery/services/compress_image_service.dart';
import 'package:native_delivery/utiils/remark_dialog.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:developer';
import '../screens/image_preview_screen.dart';
import 'package:device_info_plus/device_info_plus.dart';

class CapturePODScreen extends StatefulWidget {
  final List<OrderList> order;
  final String addressId;
  final String address;
  final String additionalRemarkStatus;

  const CapturePODScreen(
      {super.key,
      required this.order,
      required this.addressId,
      required this.address,
      required this.additionalRemarkStatus});

  @override
  State<CapturePODScreen> createState() => _CapturePODScreenState();
}

class _CapturePODScreenState extends State<CapturePODScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // _initializeCamera();
    _checkCameraPermissionAndInitialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      // _initializeCamera();

      _checkCameraPermissionAndInitialize();
    }
  }

  Future<void> _showPermissionDialog(String permission) async {
    await showDialog(
      context: context,
      builder: (context) => RemarkDialog(
        title: '$permission Permission Required',
        message: 'Please enable $permission permission in settings to proceed.',
        confirmText: 'Open Settings',
        cancelText: 'Cancel',
        onConfirm: () async {
          Navigator.pop(context);
          await openAppSettings(); // Open the device settings
        },
        onCancel: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _checkCameraPermissionAndInitialize() async {
    PermissionStatus status = await Permission.camera.status;
    if (status.isGranted) {
      await _initializeCamera();
    } else if (status.isDenied) {
      await Permission.camera.request();
      _checkCameraPermissionAndInitialize(); // Retry after requesting permission
    } else if (status.isPermanentlyDenied) {
      _showPermissionDialog('Camera');
    }
  }

  Future<void> _initializeCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras != null && cameras!.isNotEmpty) {
        _cameraController = CameraController(cameras![0], ResolutionPreset.low,
            enableAudio: false);

        await _cameraController?.initialize();
        if (!mounted) return;

        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      log('Error initializing camera: $e');
      setState(() {
        _isCameraInitialized = false;
      });
    }
  }

  Future<void> _captureImage(BuildContext context) async {
    log("additionalRemarkStatus: ${widget.additionalRemarkStatus}");
    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final XFile image = await _cameraController!.takePicture();
        if (!mounted) return;
        log("image clicked");
        // Navigate to ImagePreviewScreen after capturing image
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImagePreviewScreen(
              imagePath: image.path,
              order: widget.order,
              addressId: widget.addressId,
              address: widget.address,
              additionalRemarkStatus: widget.additionalRemarkStatus,
            ),
          ),
        );
      }
    } catch (e) {
      log('Error capturing image: $e');
    }
  }

  // Future<void> _pickFromGallery(BuildContext context) async {
  //   final ImagePicker picker = ImagePicker();
  //   final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  //   if (image != null && mounted) {
  //     log("image choosed");
  //     String compressedImagePath = await compressImage(image.path);

  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => ImagePreviewScreen(
  //           imagePath: compressedImagePath,
  //           order: widget.order,
  //           addressId: widget.addressId,
  //           address: widget.address,
  //           additionalRemarkStatus: widget.additionalRemarkStatus,
  //         ),
  //       ),
  //     );
  //   }
  // }

  Future<void> _pickFromGallery(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    PermissionStatus permissionStatus;

    // Platform-specific permission checks
    if (Platform.isAndroid) {
      // Get Android version to determine permissions
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      // Check if the device is running Android 13+ (API level 33)
      final bool isAndroid13OrAbove = androidInfo.version.sdkInt >= 33;

      // Check permission based on Android version
      if (isAndroid13OrAbove) {
        permissionStatus = await Permission.photos.status;
      } else {
        permissionStatus = await Permission.storage.status;
      }
    } else if (Platform.isIOS) {
      // For iOS, always check for Permission.photos
      permissionStatus = await Permission.photos.status;
    } else {
      log("Unsupported platform");
      return;
    }

    // Handle permission granted case
    if (permissionStatus.isGranted || permissionStatus.isLimited) {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        log("Image selected from gallery");
        String compressedImagePath = await compressImage(image.path);
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImagePreviewScreen(
              imagePath: compressedImagePath,
              order: widget.order,
              addressId: widget.addressId,
              address: widget.address,
              additionalRemarkStatus: widget.additionalRemarkStatus,
            ),
          ),
        );
      }
    } else if (permissionStatus.isDenied) {
      log("Permission denied!");
      // Request the appropriate permission based on platform and version
      final Permission requestedPermission = Platform.isAndroid
          ? (permissionStatus == Permission.photos
              ? Permission.photos
              : Permission.storage)
          : Permission.photos;

      final result = await requestedPermission.request();
      log('Permission request result: $result');
      if (result.isGranted) {
        if (!context.mounted) return;
        _pickFromGallery(context); // Retry after requesting permission
      }else if(result.isLimited){
        if(!context.mounted)return;
        _pickFromGallery(context);
      }else {
        log('permission denied!');
        _showPermissionDialog('Photos');
      }
    } else if (permissionStatus.isPermanentlyDenied) {
      log('persmission denied: $permissionStatus');
      _showPermissionDialog('Photos');
    } 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildCapturePODAppBar(),
      body: _isCameraInitialized
          ? Stack(
              children: [
                CameraPreview(_cameraController!),
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingActionButton(
                      onPressed: () => _captureImage(context),
                      backgroundColor: Colors.black,
                      child: const Icon(
                        Icons.camera,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
    );
  }

  AppBar _buildCapturePODAppBar() {
    return AppBar(
      title: const Text('Capture POD'),
      backgroundColor: Colors.black, // Setting the background color to black
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 24,
      ),
      foregroundColor: Colors.white, // Setting the text color to white
      actions: [
        IconButton(
          icon: const Icon(Icons.photo_library),
          onPressed: () {
            _pickFromGallery(context);
          },
          tooltip: 'Select from Gallery',
        ),
      ],
    );
  }
}
