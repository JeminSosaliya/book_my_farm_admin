import 'package:flutter/foundation.dart';

class Banner {
  final String id;
  final String title;
  final String description;
  final String image;
  final String status;
  final String link;
  final int order;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isActive => status.toLowerCase() == 'active';
  String get imageUrl => image;

  Banner({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.status,
    required this.link,
    required this.order,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      status: json['status'] ?? '',
      link: json['link'] ?? '',
      order: json['order'] ?? 0,
      createdAt:
          json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      updatedAt:
          json['updatedAt'] != null
              ? DateTime.parse(json['updatedAt'])
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'status': status,
      'link': link,
      'order': order,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Banner copyWith({
    String? id,
    String? title,
    String? description,
    String? image,
    String? status,
    String? link,
    int? order,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Banner(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      image: image ?? this.image,
      status: status ?? this.status,
      link: link ?? this.link,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
