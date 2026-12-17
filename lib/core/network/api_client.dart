import 'package:dio/dio.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  static const String _mobileApiKey = String.fromEnvironment('MOBILE_API_KEY');
  late Dio dio;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    final headers = <String, dynamic>{
      'Accept': 'application/json',
      if (_mobileApiKey.isNotEmpty) 'X-Mobile-Key': _mobileApiKey,
    };

    dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: headers,
    ));
  }
}
