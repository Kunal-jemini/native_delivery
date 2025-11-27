import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

Future<bool> isLocationPermissionEnabled() async {
  var status = await Permission.location.status;

  if (status.isGranted) {
    // Location permission is granted
    return true;
  } else if (status.isDenied) {
    // Request permission if it was denied
    PermissionStatus permissionStatus = await Permission.location.request();

    if (permissionStatus.isGranted) {
      return true;
    } else {
      return false;
    }
  } else if (status.isPermanentlyDenied) {
    return false;
  } else {
    log('Location permission denied or restricted.');
    return false;
  }
}

Future<bool> isCameraEnabled() async {
  var status = await Permission.camera.status;

  if (status.isGranted) {
    // Camera permission is granted
    return true;
  } else if (status.isDenied) {
    // Request permission if it was denied
    PermissionStatus permissionStatus = await Permission.camera.request();

    if (permissionStatus.isGranted) {
      return true;
    } else {
      return false;
    }
  } else if (status.isPermanentlyDenied) {
    return false;
  } else {
    log('Camera permission denied or restricted.');
    return false;
  }
}
