import 'dart:developer';
import 'package:book_my_farm_admin/providers/auth_provider.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:book_my_farm_admin/utils/dio_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/banner.dart' as app_banner;

class BannerProvider with ChangeNotifier {
  BannerProvider(AuthProvider authProvider);

  List<app_banner.Banner> _banners = [];
  bool _isLoading = false;
  String? _error;

  List<app_banner.Banner> get banners => _banners;

  bool get isLoading => _isLoading;

  String? get error => _error;
  static const String _tokenKey = 'auth_token';

  Future<void> fetchBanners() async {
    try {
      _isLoading = true;
      notifyListeners();

      final Response response = await DioClient.instance.get(
        ApiConfig.BANNERS_ENDPOINT,
      );

      log('Banners API Response: ${response.data}');

      if (response.data == null || response.data is! Map<String, dynamic>) {
        _banners = [];
        return;
      }

      final Map<String, dynamic> responseData = response.data;
      final dynamic bannersData = responseData['data'];

      if (bannersData == null || bannersData is! List) {
        _banners = [];
        return;
      }

      _banners =
          bannersData
              .map((dynamic banner) {
                try {
                  return app_banner.Banner.fromJson(
                    banner as Map<String, dynamic>,
                  );
                } catch (e) {
                  log('Error parsing banner data: $e');
                  return null;
                }
              })
              .whereType<app_banner.Banner>()
              .toList();
      _banners.sort((a, b) => a.order.compareTo(b.order));
      log('Fetched ${_banners.length} banners');
    } catch (e) {
      log('Error fetching banners: $e');
      _banners = [];
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addBanner(
    app_banner.Banner banner, {
    required File imageFile,
  }) async {
    _isLoading = true;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.BASE_URL}/banners'),
      );

      // Add authorization header
      // final String? token = _authProvider.token;
      final String? savedToken = prefs.getString(_tokenKey);
      if (savedToken == null) throw Exception('No auth token available');

      request.headers.addAll({
        'Authorization': 'Bearer $savedToken',
        'accept': 'application/json',
      });

      // Add banner data as fields
      request.fields['title'] = banner.title;
      request.fields['description'] = banner.description;
      request.fields['status'] = banner.status;
      request.fields['link'] = banner.link;
      request.fields['order'] = banner.order.toString();

      // Add the image file
      final http.ByteStream imageStream = http.ByteStream(imageFile.openRead());
      final int imageLength = await imageFile.length();

      final http.MultipartFile multipartFile = http.MultipartFile(
        'image',
        imageStream,
        imageLength,
        filename: imageFile.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      // Send the request
      final http.StreamedResponse streamedResponse = await request.send();
      final http.Response response = await http.Response.fromStream(
        streamedResponse,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final newBanner = app_banner.Banner.fromJson(responseData['data']);
          _banners.add(newBanner);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
      return false;
    } catch (e) {
      log('Error adding banner: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBanner(String bannerId) async {
    try {
      final Response response = await DioClient.instance.delete(
        '${ApiConfig.BANNERS_ENDPOINT}/$bannerId',
        options: Options(
          headers: {
            'Authorization':
                'Bearer ${DioClient.instance.options.headers['Authorization']?.toString().split(' ').last}',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        // Remove the banner from the local list
        _banners.removeWhere((banner) => banner.id == bannerId);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting banner: $e');
      return false;
    }
  }

  /// Reset provider state on logout
  void resetState() {
    _banners = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
