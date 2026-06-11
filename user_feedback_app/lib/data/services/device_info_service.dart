import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// Simple data holder for the information we capture about the
/// submitting user's device.
class DeviceDetails {
  final String model;
  final String os;
  final String osVersion;

  const DeviceDetails({
    required this.model,
    required this.os,
    required this.osVersion,
  });
}

/// Reads basic information about the current device for inclusion in
/// feedback submissions.
class DeviceInfoService {
  final DeviceInfoPlugin _deviceInfo;

  DeviceInfoService({DeviceInfoPlugin? deviceInfo})
      : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  Future<DeviceDetails> getDeviceDetails() async {
    try {
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        return DeviceDetails(
          model: '${info.manufacturer} ${info.model}',
          os: 'Android',
          osVersion: info.version.release,
        );
      } else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        return DeviceDetails(
          model: info.utsname.machine,
          os: 'iOS',
          osVersion: info.systemVersion,
        );
      }
    } catch (_) {
      // Fall through to the default below.
    }

    return const DeviceDetails(
      model: 'Unknown device',
      os: 'Unknown OS',
      osVersion: 'Unknown',
    );
  }
}
