import 'dart:io';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late Dio dio;
  late CookieJar cookieJar;
  bool _initialized = false;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Protection': '1',
        },
      ),
    );
  }

  Future<void> init() async {
    if (_initialized) return;

    final initialBaseUrl = await AppConfig.getBaseUrl();
    dio.options.baseUrl = initialBaseUrl;

    if (!kIsWeb) {
      final appDocDir = await getApplicationDocumentsDirectory();
      final cookiePath = '${appDocDir.path}/.cookies';
      await Directory(cookiePath).create(recursive: true);
      cookieJar = PersistCookieJar(storage: FileStorage(cookiePath));
    } else {
      cookieJar = CookieJar();
    }

    // 1. Dynamic headers and baseUrl interceptor MUST RUN FIRST
    // so options.uri has the host when CookieManager looks up cookies
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final baseUrl = await AppConfig.getBaseUrl();
          final origin = await AppConfig.getOrigin();

          options.baseUrl = baseUrl;
          options.headers['Origin'] = origin;
          options.headers['X-CSRF-Protection'] = '1';

          return handler.next(options);
        },
      ),
    );

    // 2. CookieManager runs AFTER baseUrl is populated on options
    dio.interceptors.add(CookieManager(cookieJar));

    _initialized = true;
  }

  Future<void> updateConfig({String? baseUrl, String? origin}) async {
    if (baseUrl != null) {
      dio.options.baseUrl = baseUrl;
      await AppConfig.setBaseUrl(baseUrl);
    }
    if (origin != null) {
      await AppConfig.setOrigin(origin);
    }
  }

  Future<void> clearCookies() async {
    await cookieJar.deleteAll();
  }
}
