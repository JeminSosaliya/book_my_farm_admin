import 'dart:developer';
import 'package:book_my_farm_admin/models/booking.dart';
import 'package:book_my_farm_admin/utils/constants.dart';
import 'package:book_my_farm_admin/utils/dio_client.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'dart:convert';

class FarmProvider with ChangeNotifier {
  List<Farm> _farms = [];

  Future<void> addFarm({
    required String name,
    required String description,
    required String propertyType,
    required String area,
    required String capacity,
    required String bedrooms,
    required String acBedrooms,
    required String normalPrice,
    required String holidayPrice,
    required String normalDiscountPercent,
    required String holidayDiscountPercent,
    required String normalDiscountedPrice,
    required String holidayDiscountedPrice,
    required String normalDeposit,
    required String holidayDeposit,
    required TimeOfDay checkInTime,
    required TimeOfDay checkOutTime,
    required String addressStreet,
    required String addressCity,
    required String addressState,
    required String addressCountry,
    required String addressZipCode,
    required double locationLatitude,
    required double locationLongitude,
    required Map<String, bool> selectedAmenities,
    required Map<String, bool> houseRules,
    required List<File> images,
    File? video,
    required String token,
    required BuildContext context,
    String? ownerName,
    required String ownerEmail,
    required String ownerPhone,
  }) async {
    try {
      log('Starting addFarm function...');
      notifyListeners();

      // Prepare form data
      final Map<String, dynamic> farmData = {
        'name': name,
        'description': description,
        'propertyType': propertyType,
        'area': area,
        'capacity': capacity,
        'bedrooms': bedrooms,
        'acBedroom': acBedrooms,
        'normalOriginalPrice': normalPrice,
        'normalDiscountPercent': normalDiscountPercent,
        'normalDiscountedPrice': normalDiscountedPrice,
        'normalDeposit': normalDeposit,
        'holidayOriginalPrice': holidayPrice,
        'holidayDiscountPercent': holidayDiscountPercent,
        'holidayDiscountedPrice': holidayDiscountedPrice,
        'holidayDeposit': holidayDeposit,
        'checkInTime': checkInTime.format(context),
        'checkOutTime': checkOutTime.format(context),
        'status': 'active',
        'amenities': selectedAmenities.entries
            .where((MapEntry<String, bool> entry) => entry.value)
            .map((MapEntry<String, bool> entry) => entry.key)
            .join(','),
        'houseRules[couples]': houseRules['couples'],
        'houseRules[pets]': houseRules['pets'],
        'houseRules[nonVeg]': houseRules['nonVeg'],
        'houseRules[smoking]': houseRules['smoking'],
        'houseRules[decoration]': houseRules['decoration'],
        'houseRules[bachelors]': houseRules['bachelors'],
        'addressStreet': addressStreet,
        'addressCity': addressCity,
        'addressState': addressState,
        'addressCountry': addressCountry,
        'addressZipCode': addressZipCode,
        'locationLatitude': locationLatitude.toString(),
        'locationLongitude': locationLongitude.toString(),
        'ownerEmail': ownerEmail,
        'ownerPhone': "91$ownerPhone",
      };

      if (ownerName != null && ownerName.isNotEmpty) {
        farmData['ownerName'] = ownerName;
      }
      log('Farm Data being sent: ${json.encode(farmData)}');
      final FormData formData = FormData.fromMap(farmData);
      // Add images
      for (int i = 0; i < images.length; i++) {
        final MultipartFile file = await MultipartFile.fromFile(
          images[i].path,
          filename: images[i].path.split('/').last,
          contentType: MediaType('image', 'jpeg'),
        );
        formData.files.addAll([MapEntry('images', file)]);
        log('Adding image ${i + 1}: ${images[i].path}');
      }
      // Add video if provided
      if (video != null) {
        final MultipartFile videoFile = await MultipartFile.fromFile(
          video.path,
          filename: video.path.split('/').last,
          contentType: MediaType('video', 'mp4'),
        );
        formData.files.add(MapEntry('video', videoFile));
        log('Adding video: ${video.path}');
      }
      log('Total files being sent: ${formData.files.length}');
      DioClient.setAuthToken(token);
      final Response response = await DioClient.instance.post(
        ApiConfig.FARMS_ENDPOINT,
        data: formData,
      );
      log("add farm status code: ${response.statusCode}");
      log("add farm response: ${response.data}");
      if (response.statusCode != 201 && response.statusCode != 200) {
        final message = response.data?['message'] ?? 'Failed to add farm';
        throw Exception(message);
      }
      await fetchFarms();
    } catch (e) {
      log('Error in addFarm function: $e');
      rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchFarms() async {
    try {
      notifyListeners();
      final Response response = await DioClient.instance.get(
        ApiConfig.FARMS_ENDPOINT,
        options: Options(
          headers: {
            'Authorization':
                'Bearer ${DioClient.instance.options.headers['Authorization']?.toString().split(' ').last}',
          },
        ),
      );
      log('Farms API Response: ${response.data}');
      if (response.data == null || response.data is! Map<String, dynamic>) {
        _farms = [];
        return;
      }
      final Map<String, dynamic> responseData = response.data;
      final dynamic farmsData = responseData['data'];
      if (farmsData == null || farmsData is! List) {
        _farms = [];
        return;
      }
      _farms =
          farmsData
              .map((dynamic farm) {
                try {
                  return Farm.fromJson(farm as Map<String, dynamic>);
                } catch (e) {
                  log('Error parsing farm data: $e');
                  return null;
                }
              })
              .whereType<Farm>()
              .toList();
      log('Fetched ${_farms.length} farms');
    } catch (e) {
      log('Error fetching farms: $e');
      _farms = [];
      rethrow;
    } finally {
      notifyListeners();  
    }
  }

  Future<void> deactivateFarm(String farmId) async {
    try {
      final Response response = await DioClient.instance.patch(
        '${ApiConfig.FARMS_ENDPOINT}/$farmId/deactivate',
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to deactivate farm');
      }
      await fetchFarms();
    } catch (e) {
      log('Error deactivating farm: $e');
      rethrow;
    }
  }

  Future<void> activateFarm(String farmId) async {
    try {
      final Response response = await DioClient.instance.patch(
        '${ApiConfig.FARMS_ENDPOINT}/$farmId/activate',
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to activate farm');
      }
      await fetchFarms();
    } catch (e) {
      log('Error activating farm: $e');
      rethrow;
    }
  }

  /// Reset provider state on logout
  void resetState() {
    _farms = [];
    notifyListeners();
  }
}
