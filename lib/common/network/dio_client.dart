import 'package:dio/dio.dart';

class DioClient {
  DioClient._();

  static Dio createOpenRouterClient({required String apiKey}) {
    return Dio(
      BaseOptions(
        baseUrl: 'https://openrouter.ai/api/v1',
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 40),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ',
        },
      ),
    );
  }
}
