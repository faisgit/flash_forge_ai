import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/env_keys.dart';
import '../../../core/errors/app_expections.dart';

/// Handles all direct communication with the Dropbox API:
/// OAuth connect flow, token storage, and file uploads.
/// Nothing above this layer (repository/viewmodel) knows these HTTP details.
class DropboxService {
  final Dio _dio;
  final _secureStorage = const FlutterSecureStorage();
  static const _tokenKey = 'dropbox_access_token';
  static const _redirectUri = 'flashforgeai://dropbox-auth';

  DropboxService({Dio? dio}) : _dio = dio ?? Dio();

  // ----- OAuth connect -----

  /// Launches Dropbox's OAuth screen in a web view and returns
  /// once the user approves or cancels.
  Future<void> connect() async {
    final authUrl = Uri.https('www.dropbox.com', '/oauth2/authorize', {
      'client_id': EnvKeys.dropboxAppKey,
      'response_type': 'code',
      'redirect_uri': _redirectUri,
      'token_access_type': 'offline',
    });

    late String result;
    try {
      result = await FlutterWebAuth2.authenticate(
        url: authUrl.toString(),
        callbackUrlScheme: 'flashforgeai',
      );
    } catch (_) {
      throw const DropboxAuthException();
    }

    final code = Uri.parse(result).queryParameters['code'];
    if (code == null) throw const DropboxAuthException();

    await _exchangeCodeForToken(code);
  }

  Future<void> _exchangeCodeForToken(String code) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.dropboxapi.com/oauth2/token',
        data: FormData.fromMap({
          'code': code,
          'grant_type': 'authorization_code',
          'client_id': EnvKeys.dropboxAppKey,
          'client_secret': EnvKeys.dropboxAppSecret,
          'redirect_uri': _redirectUri,
        }),
      );

      final accessToken = response.data?['access_token'] as String?;
      if (accessToken == null) throw const DropboxAuthException();

      await _secureStorage.write(key: _tokenKey, value: accessToken);
    } on DioException {
      throw const DropboxAuthException();
    }
  }

  Future<bool> isConnected() async {
    final token = await _secureStorage.read(key: _tokenKey);
    return token != null;
  }

  Future<void> disconnect() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  // ----- Upload -----

  /// Uploads a JSON string (a serialized deck) to the user's
  /// Dropbox under /<filename>.json
  Future<void> uploadJson({required String filename, required String jsonContent}) async {
    final token = await _secureStorage.read(key: _tokenKey);
    if (token == null) throw const DropboxAuthException();

    try {
      await _dio.post<void>(
        '${AppConstants.dropBoxContentUrl}/files/upload',
        data: jsonContent,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/octet-stream',
            'Dropbox-API-Arg': jsonEncode({
              'path': '/$filename',
              'mode': 'add',
              'autorename': true,
              'mute': false,
            }),
          },
        ),
      );
    } on DioException catch (e) {
      throw DropboxUploadException(e.response?.data?.toString());
    }
  }
}