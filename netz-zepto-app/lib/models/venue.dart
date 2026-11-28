import 'package:flutter/material.dart';
import '../theme/nz_theme.dart';

class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.locality,
    required this.city,
    required this.sports,
    required this.rating,
    required this.ratingCount,
    required this.pricePerHour,
    required this.courts,
    required this.accentColor,
    this.distanceKm,
    this.amenities = const [],
    this.isOpen = true,
  });

  final String id;
  final String name;
  final String locality;
  final String city;
  final List<String> sports;
  final double rating;
  final int ratingCount;
  final int pricePerHour;
  final int courts;
  final Color accentColor;
  final double? distanceKm;
  final List<String> amenities;
  final bool isOpen;

  String get fullLocation => '$locality, $city';
  String get priceLabel => '₹$pricePerHour/hr';
  String get distanceLabel =>
      distanceKm != null ? '${distanceKm!.toStringAsFixed(1)} km' : '';
}
