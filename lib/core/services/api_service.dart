
import 'package:dio/dio.dart';

class ApiService {
  late final Dio dio;

  ApiService({
    String baseUrl = '',
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );
  }

  Future<dynamic> get(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await dio.get(
      url,
      queryParameters: queryParameters,
    );

    return response.data;
  }
}
