import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'dart:io';
import '../models/banner.dart' as app_banner;
import '../utils/constants.dart';
import '../utils/dio_client.dart';
import '../providers/auth_provider.dart';
import 'package:dio/dio.dart';

class BannerProvider with ChangeNotifier {
  final AuthProvider _authProvider;

  BannerProvider(this._authProvider);

  List<app_banner.Banner> _banners = [];
  bool _isLoading = false;
  String? _error;

  List<app_banner.Banner> get banners => _banners;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBanners() async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await DioClient.instance.get(ApiConfig.BANNERS_ENDPOINT);

      log('Banners API Response: ${response.data}');

      if (response.data == null || response.data is! Map<String, dynamic>) {
        _banners = [];
        return;
      }

      final Map<String, dynamic> responseData = response.data;
      final bannersData = responseData['data'];

      if (bannersData == null || bannersData is! List) {
        _banners = [];
        return;
      }

      _banners =
          bannersData
              .map((banner) {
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

      // Sort banners by order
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

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.BASE_URL}/banners'),
      );

      // Add authorization header
      final token = _authProvider.token;
      if (token == null) throw Exception('No auth token available');

      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'accept': 'application/json',
      });

      // Add banner data as fields
      request.fields['title'] = banner.title;
      request.fields['description'] = banner.description;
      request.fields['status'] = banner.status;
      request.fields['link'] = banner.link;
      request.fields['order'] = banner.order.toString();

      // Add the image file
      final imageStream = http.ByteStream(imageFile.openRead());
      final imageLength = await imageFile.length();

      final multipartFile = http.MultipartFile(
        'image',
        imageStream,
        imageLength,
        filename: imageFile.path.split('/').last,
        contentType: MediaType('image', 'jpeg'),
      );
      request.files.add(multipartFile);

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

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

  Future<bool> updateBanner(app_banner.Banner banner) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('YOUR_API_ENDPOINT/banners/${banner.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(banner.toJson()),
      );

      if (response.statusCode == 200) {
        final updatedBanner = app_banner.Banner.fromJson(
          json.decode(response.body),
        );
        final index = _banners.indexWhere((b) => b.id == banner.id);
        if (index != -1) {
          _banners[index] = updatedBanner;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBanner(String bannerId) async {
    try {
      final response = await DioClient.instance.delete(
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
}
