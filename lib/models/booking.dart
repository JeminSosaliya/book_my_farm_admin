import 'package:flutter/material.dart';

class Booking {
  final String id;
  final Farm farm;
  final Client client;
  final DateTime bookingDatetime;
  final DateTime checkinDatetime;
  final DateTime checkoutDatetime;
  final String status;
  final int guests;
  final Payment? payment;
  final List<String> farmImages;
  final String? farmVideo;
  final String? notes;

  Booking({
    required this.id,
    required this.farm,
    required this.client,
    required this.bookingDatetime,
    required this.checkinDatetime,
    required this.checkoutDatetime,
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
    DateTime? bookingDatetime,
    DateTime? checkinDatetime,
    DateTime? checkoutDatetime,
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
      bookingDatetime: bookingDatetime ?? this.bookingDatetime,
      checkinDatetime: checkinDatetime ?? this.checkinDatetime,
      checkoutDatetime: checkoutDatetime ?? this.checkoutDatetime,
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
      bookingDatetime: DateTime.parse(
        json['bookingDatetime'] ?? DateTime.now().toIso8601String(),
      ),
      checkinDatetime: DateTime.parse(
        json['checkinDatetime'] ?? DateTime.now().toIso8601String(),
      ),
      checkoutDatetime: DateTime.parse(
        json['checkoutDatetime'] ?? DateTime.now().toIso8601String(),
      ),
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
      'bookingDatetime': bookingDatetime.toIso8601String(),
      'checkinDatetime': checkinDatetime.toIso8601String(),
      'checkoutDatetime': checkoutDatetime.toIso8601String(),
      'status': status,
      'guests': guests,
      if (payment != null) 'payment': payment!.toJson(),
      'farm_images': farmImages,
      'farm_video': farmVideo,
      'notes': notes,
    };
  }

  bool isToday() {
    final now = DateTime.now();
    return checkinDatetime.year == now.year &&
        checkinDatetime.month == now.month &&
        checkinDatetime.day == now.day;
  }

  bool isCheckinToday() {
    final now = DateTime.now();
    return checkinDatetime.year == now.year &&
        checkinDatetime.month == now.month &&
        checkinDatetime.day == now.day;
  }

  bool isUpcoming() {
    return checkinDatetime.isAfter(DateTime.now());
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
  final double latitude;
  final double longitude;

  Location({
    required this.address,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      address: json['address'] ?? '',
      city: json['city'] ?? '',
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
  final String name;
  final String phone;
  final String email;
  final String address;

  Client({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'phone': phone, 'email': email, 'address': address};
  }
}

class Payment {
  final int totalAmount;
  final int advancePaid;
  final int pendingAmount;

  Payment({
    required this.totalAmount,
    required this.advancePaid,
    required this.pendingAmount,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      totalAmount: json['totalAmount'],
      advancePaid: json['advancePaid'],
      pendingAmount: json['pendingAmount'],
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
      'totalAmount': totalAmount,
      'advancePaid': advancePaid,
      'pendingAmount': pendingAmount,
    };
  }
}
