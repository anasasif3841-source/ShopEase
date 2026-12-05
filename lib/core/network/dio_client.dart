import 'package:dio/dio.dart';
import '../config/app_config.dart';

class DioClient {
  DioClient() : dio = Dio(BaseOptions(
    baseUrl: AppConfig.productsBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));
  final Dio dio;
}
