import 'package:flutter/material.dart';

class Booking {
  final String id;
  final String status;
  final DateTime bookingDatetime;
  final DateTime checkInDatetime;
  final DateTime checkoutDatetime;
  final String checkinTime;
  final String checkoutTime;
  final int guests;
  final String? notes;
  final Farm farm;
  final Client client;
  final FarmOwner? farmOwner;
  final Payment? payment;
  final List<String> farmImages;
  final String? farmVideo;

  Booking({
    required this.id,
    required this.farm,
    required this.client,
    required this.farmOwner,
    required this.bookingDatetime,
    required this.checkInDatetime,
    required this.checkoutDatetime,
    required this.checkinTime,
    required this.checkoutTime,
    required this.status,
    required this.guests,
    this.payment,
    required this.farmImages,
    this.farmVideo,
    this.notes,
  });

  Booking copyWith({
    String? id,
    Farm? farm,
    Client? client,
    FarmOwner? farmOwner,
    DateTime? bookingDatetime,
    DateTime? checkInDatetime,
    DateTime? checkoutDatetime,
    String? checkinTime,
    String? checkoutTime,
    String? status,
    int? guests,
    Payment? payment,
    List<String>? farmImages,
    String? farmVideo,
    String? notes,
  }) {
    return Booking(
      id: id ?? this.id,
      farm: farm ?? this.farm,
      client: client ?? this.client,
      farmOwner: farmOwner ?? this.farmOwner,
      bookingDatetime: bookingDatetime ?? this.bookingDatetime,
      checkInDatetime: checkInDatetime ?? this.checkInDatetime,
      checkoutDatetime: checkoutDatetime ?? this.checkoutDatetime,
      checkinTime: checkinTime ?? this.checkinTime,
      checkoutTime: checkoutTime ?? this.checkoutTime,
      status: status ?? this.status,
      guests: guests ?? this.guests,
      payment: payment ?? this.payment,
      farmImages: farmImages ?? this.farmImages,
      farmVideo: farmVideo ?? this.farmVideo,
      notes: notes ?? this.notes,
    );
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] ?? '',
      farm: Farm.fromJson(json['farm'] ?? {}),
      client: Client.fromJson(json['client'] ?? {}),
      farmOwner:
          json['farmOwner'] != null
              ? FarmOwner.fromJson(json['farmOwner'])
              : null,
      bookingDatetime: DateTime.parse(
        json['bookingDatetime'] ?? DateTime.now().toIso8601String(),
      ),
      checkInDatetime: DateTime.parse(
        json['checkinDatetime'] ?? DateTime.now().toIso8601String(),
      ),
      checkoutDatetime: DateTime.parse(
        json['checkoutDatetime'] ?? DateTime.now().toIso8601String(),
      ),
      checkinTime: json['checkinTime'] ?? '',
      checkoutTime: json['checkoutTime'] ?? '',
      status: json['status']?.toLowerCase() ?? '',
      guests: json['guests'] ?? 0,
      payment:
          json['payment'] != null ? Payment.fromJson(json['payment']) : null,
      farmImages: List<String>.from(json['farm_images'] ?? []),
      farmVideo: json['farm_video'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farm': farm.toJson(),
      'client': client.toJson(),
      if (farmOwner != null) 'farmOwner': farmOwner!.toJson(),
      'bookingDatetime': bookingDatetime.toIso8601String(),
      'checkinDatetime': checkInDatetime.toIso8601String(),
      'checkoutDatetime': checkoutDatetime.toIso8601String(),
      'checkinTime': checkinTime,
      'checkoutTime': checkoutTime,
      'status': status,
      'guests': guests,
      if (payment != null) 'payment': payment!.toJson(),
      'farm_images': farmImages,
      'farm_video': farmVideo,
      'notes': notes,
    };
  }

  bool isToday() {
    final DateTime now = DateTime.now();
    return checkInDatetime.year == now.year &&
        checkInDatetime.month == now.month &&
        checkInDatetime.day == now.day;
  }

  bool isCheckInToday() {
    final DateTime now = DateTime.now();
    return checkInDatetime.year == now.year &&
        checkInDatetime.month == now.month &&
        checkInDatetime.day == now.day;
  }

  bool isUpcoming() {
    return checkInDatetime.isAfter(DateTime.now());
  }

  bool isPast() {
    return checkoutDatetime.isBefore(DateTime.now());
  }

  bool isCancelled() {
    return status.toLowerCase() == 'cancelled';
  }

  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String getStatusText() {
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }
}

class Farm {
  final String id;
  final String name;
  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final Location location;
  final String propertyType;
  final double area;
  final List<String> images;

  Farm({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerEmail,
    required this.location,
    required this.propertyType,
    required this.area,
    required this.images,
  });

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      ownerName: json['owner_name'] ?? '',
      ownerPhone: json['ownerPhone'] ?? '',
      ownerEmail: json['ownerEmail'] ?? '',
      location: Location.fromJson(json['location'] ?? {}),
      propertyType: json['propertyType'] ?? '',
      area: _parseDouble(json['area']),
      images: List<String>.from(json['images'] ?? []),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'owner_name': ownerName,
      'ownerPhone': ownerPhone,
      'ownerEmail': ownerEmail,
      'location': location.toJson(),
      'propertyType': propertyType,
      'area': area,
      'images': images,
    };
  }
}

class Location {
  final String address;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final double latitude;
  final double longitude;

  Location({
    required this.address,
    required this.city,
    required this.country,
    required this.zipCode,
    required this.state,
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      zipCode: json['zipCode'] ?? '',
      state: json['state'] ?? '',
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;

  Client({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'id': id,
    };
  }
}

class FarmOwner {
  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isVerified;
  final bool isProfileComplete;

  FarmOwner({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.isVerified,
    required this.isProfileComplete,
  });

  factory FarmOwner.fromJson(Map<String, dynamic> json) {
    return FarmOwner(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      isVerified: json['isVerified'] ?? '',
      isProfileComplete: json['isProfileComplete'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'isVerified': isVerified,
      'isProfileComplete': isProfileComplete,
      'id': id,
    };
  }
}

class Payment {
  final int totalAmount;
  final int advancePaid;
  final int pendingAmount;
  final String currency;

  Payment({
    required this.totalAmount,
    required this.advancePaid,
    required this.pendingAmount,
    required this.currency,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      totalAmount: json['totalAmount'],
      advancePaid: json['advancePaid'],
      pendingAmount: json['pendingAmount'],
      currency: json['currency'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAmount': totalAmount,
      'advancePaid': advancePaid,
      'pendingAmount': pendingAmount,
      'currency': currency,
    };
  }
}
