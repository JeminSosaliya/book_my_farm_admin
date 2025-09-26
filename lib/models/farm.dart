import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Farm {
  final String id;
  final String name;
  final String description;
  final int normalOriginalPrice;
  final int normalDiscountedPrice;
  final int holidayDiscountedPrice;
  final int holidayOriginalPrice;
  final int averageRating;
  final int normalDeposit;
  final int holidayDeposit;
  final int area;
  final String propertyType;
  final int gatheringCapacity;
  final int sleepingCapacity;
  // final int bathrooms;
  final int acBedroom;
  final int bedrooms;
  final int capacity;
  final String checkInTime;
  final String checkOutTime;
  final Availability? availability;
  // final int? securityDeposit;
  final List<String> amenities;
  final Contact contact;
  final Address address;
  final Location location;
  final HouseRules houseRules;
  final List<String> images;
  final String? video;
  final String status;
  final List<Review> reviews;
  final DateTime createdAt;
  final String? ownerName;

  Farm({
    required this.id,
    required this.name,
    required this.description,
    required this.normalOriginalPrice,
    required this.normalDiscountedPrice,
    required this.holidayDiscountedPrice,
    required this.holidayOriginalPrice,
    required this.averageRating,
    required this.normalDeposit,
    required this.holidayDeposit,
    required this.area,
    required this.propertyType,
    required this.gatheringCapacity,
    required this.sleepingCapacity,
    // required this.bathrooms,
    required this.acBedroom,
    required this.bedrooms,
    required this.capacity,
    required this.checkInTime,
    required this.checkOutTime,
    this.availability,
     // this.securityDeposit,
    required this.amenities,
    required this.contact,
    required this.address,
    required this.location,
    required this.houseRules,
    required this.images,
    this.video,
    required this.status,
    required this.reviews,
    required this.createdAt,
    this.ownerName,
  });

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: json['_id'] ?? "",
      name: json['name'] ?? "",
      description: json['description'] as String? ?? "",
      averageRating: json['averageRating'] ?? 0,
      normalOriginalPrice: json['normalOriginalPrice'] ?? 0,
      normalDiscountedPrice: json['normalDiscountedPrice'] ?? 0,
      holidayDiscountedPrice: json['holidayDiscountedPrice'] ?? 0,
      holidayOriginalPrice: json['holidayOriginalPrice'] ?? 0,
      normalDeposit: json['normalDeposit'] ?? 0,
      holidayDeposit: json['holidayDeposit'] ?? 0,
      area: json['area'] is int
          ? json['area']
          : int.tryParse(json['area']?.toString() ?? '0') ?? 0,
      propertyType: json['propertyType'] as String? ?? "",
      gatheringCapacity: json['gatheringCapacity'] ?? json['capacity'],
      sleepingCapacity: json['sleepingCapacity'] ?? json['capacity'],
      // bathrooms: json['bathrooms'] is int
      //     ? json['bathrooms']
      //     : int.tryParse(json['bathrooms']?.toString() ?? '0') ?? 0,
      bedrooms: json['bedrooms'] is int
          ? json['bedrooms']
          : int.tryParse(json['bedrooms']?.toString() ?? '0') ?? 0,
      acBedroom: json['acBedroom'] is int
          ? json['acBedroom']
          : int.tryParse(json['acBedroom']?.toString() ?? '0') ?? 0,
      capacity: json['capacity'] is int
          ? json['capacity']
          : int.tryParse(json['capacity']?.toString() ?? '0') ?? 0,
      checkInTime: json['checkInTime'] as String? ?? "",
      checkOutTime: json['checkOutTime'] as String? ?? "",
      availability: json['availability'] != null
          ? Availability.fromJson(json['availability'])
          : null,
      // securityDeposit: json['securityDeposit'] is int
      //     ? json['securityDeposit']
      //     : int.tryParse(json['securityDeposit']?.toString() ?? '0') ?? 0,
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      contact: Contact.fromJson(json['contact'] ?? {}),
      address: Address.fromJson(json['address'] ?? {}),
      location: Location.fromJson(json['location'] ?? {}),
      houseRules: HouseRules.fromJson(json['houseRules'] ?? {}),
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      video: json['video']?.toString(),
      status: json['status'] as String? ?? "",
      reviews: (json['reviews'] as List?)?.map((e) => Review.fromJson(e)).toList() ?? [],
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      ownerName: json['ownerName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'normalOriginalPrice': normalOriginalPrice,
    'normalDiscountedPrice': normalDiscountedPrice,
    'holidayDiscountedPrice': holidayDiscountedPrice,
    'holidayOriginalPrice': holidayOriginalPrice,
    'averageRating': averageRating,
    'normalDeposit': normalDeposit,
    'holidayDeposit': holidayDeposit,
    'area': area,
    'propertyType': propertyType,
    'gatheringCapacity': gatheringCapacity,
    'sleepingCapacity': sleepingCapacity,
    // 'bathrooms': bathrooms,
    'bedrooms': bedrooms,
    'acBedroom': acBedroom,
    'capacity': capacity,
    'checkInTime': checkInTime,
    'checkOutTime': checkOutTime,
    'availability': availability?.toJson(),
    // 'securityDeposit': securityDeposit,
    'amenities': amenities,
    'contact': contact.toJson(),
    'address': address.toJson(),
    'location': location.toJson(),
    'houseRules': houseRules.toJson(),
    'images': images,
    'video': video,
    'status': status,
    'reviews': reviews.map((e) => e.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'ownerName': ownerName,
  };
}

class Availability {
  final DateTime? startDate;
  final DateTime? endDate;

  Availability({required this.startDate, required this.endDate});

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      startDate: DateTime.tryParse(json['startDate'])??DateTime.now(),
      endDate: DateTime.tryParse(json['endDate'])??DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
    };
  }
}

class Contact {
  final String? phone;
  final String? email;

  Contact({this.phone, this.email});

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      phone: json['phone'] ?? json['ownerPhone'],
      email: json['email'] ?? json['ownerEmail'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'phone': phone, 'email': email};
  }
}

class Address {
  final String street;
  final String city;
  final String state;
  final String country;
  final String zipCode;

  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      zipCode: json['zipCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'zipCode': zipCode,
    };
  }

  @override
  String toString() {
    return '$street, $city, $state, $country - $zipCode';
  }
}

class Location {
  final double latitude;
  final double longitude;

  Location({required this.latitude, required this.longitude});

  factory Location.fromJson(Map<String, dynamic> json) {
    final lat = json['latitude'];
    final lng = json['longitude'];
    return Location(
      latitude:
          (lat is num)
              ? lat.toDouble()
              : double.tryParse(lat?.toString() ?? '0') ?? 0.0,
      longitude:
          (lng is num)
              ? lng.toDouble()
              : double.tryParse(lng?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'latitude': latitude, 'longitude': longitude};
  }

  LatLng toLatLng() {
    return LatLng(latitude, longitude);
  }
}

class HouseRules {
  final bool couples;
  final bool pets;
  final bool nonVeg;
  final bool smoking;
  final bool decoration;
  final bool bachelors;

  HouseRules({
    required this.couples,
    required this.pets,
    required this.nonVeg,
    required this.smoking,
    required this.decoration,
    required this.bachelors,
  });

  factory HouseRules.fromJson(Map<String, dynamic> json) {
    return HouseRules(
      couples: json['couples'],
      pets: json['pets'],
      nonVeg: json['nonVeg'],
      smoking: json['smoking'],
      decoration: json['decoration'],
      bachelors: json['bachelors'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'couples': couples,
      'pets': pets,
      'nonVeg': nonVeg,
      'smoking': smoking,
      'decoration': decoration,
      'bachelors': bachelors,
    };
  }
}

class Review {
  final String name;
  final double rating;
  final String comment;
  final DateTime timestamp;

  Review({
    required this.name,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      name: json['name'],
      rating: json['rating'],
      comment: json['comment'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'rating': rating,
      'comment': comment,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
