import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:medical_device_tracking/di/di.dart';
import 'package:medical_device_tracking/model/count_device_analytic.dart';
import 'package:medical_device_tracking/network/dio_config/dio_config.dart';
import 'package:medical_device_tracking/network/url/app_url.dart';

class GetCountCorrectedDevice {
  /// Trả về null khi không lấy được số liệu.
  static Future<int?> getCountCorrectedDevice() async {
    final dio = getIt<DioConfig>().dio;
    final String getCountCorrectedDevice = EndPoints.getCountDevice;

    try {
      final response = await dio.get(
          getCountCorrectedDevice,
          queryParameters: {
            'status' : 'corrected'
          }
      );

      if (response.statusCode == 200) {
        final data = CountDeviceAnalytic.fromJson(response.data);

        return data.dataLength;
      }

      else {
        return null;
      }
    }

    on DioException catch(e,s) {
      log(e.toString());
      log(s.toString());

      return null;
    }

    catch(e,s) {
      log(e.toString());
      log(s.toString());

      return null;
    }
  }
}