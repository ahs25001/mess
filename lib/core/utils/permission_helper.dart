import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

abstract class PermissionHelper {
  /// Handles storage permissions dynamically based on platform and Android version.
  /// Returns `true` if storage permission is granted.
  static Future<bool> handleStoragePermission() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }

    if (Platform.isAndroid) {
      // Check storage status for Android 12 and below
      var storageStatus = await Permission.storage.status;

      if (storageStatus.isGranted) {
        return true;
      }

      if (storageStatus.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }

      final result = await Permission.storage.request();
      if (result.isGranted) {
        return true;
      }

      // For Android 13+ (API 33+), check photos permission as fallback
      var photosStatus = await Permission.photos.status;
      if (photosStatus.isGranted) {
        return true;
      }

      final photosResult = await Permission.photos.request();
      if (photosResult.isGranted) {
        return true;
      }

      if (result.isPermanentlyDenied || photosResult.isPermanentlyDenied) {
        await openAppSettings();
      }

      return false;
    } else if (Platform.isIOS) {
      var status = await Permission.storage.status;
      if (status.isGranted) {
        return true;
      }

      if (status.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }

      final result = await Permission.storage.request();
      if (result.isPermanentlyDenied) {
        await openAppSettings();
      }
      return result.isGranted;
    }

    return true;
  }
}
