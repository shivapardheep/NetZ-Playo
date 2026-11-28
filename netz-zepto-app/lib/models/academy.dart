import 'package:flutter/material.dart';

class Academy {
  const Academy({
    required this.id,
    required this.name,
    required this.branchName,
    required this.locality,
    required this.sports,
    required this.rating,
    required this.ratingCount,
    required this.coachCount,
    required this.programs,
    required this.monthlyPrice,
    required this.accentColor,
    this.isNetZOwned = false,
    this.batchCount = 0,
  });

  final String id;
  final String name;
  final String branchName;
  final String locality;
  final List<String> sports;
  final double rating;
  final int ratingCount;
  final int coachCount;
  final List<String> programs;
  final int monthlyPrice;
  final Color accentColor;
  final bool isNetZOwned;
  final int batchCount;

  String get priceLabel => '₹$monthlyPrice/month';
  String get coachLabel => '$coachCount ${coachCount == 1 ? 'coach' : 'coaches'}';
}

class Coach {
  const Coach({
    required this.id,
    required this.name,
    required this.specialisation,
    required this.experienceYears,
    required this.rating,
    required this.accentColor,
    this.branchName = '',
  });

  final String id;
  final String name;
  final String specialisation;
  final int experienceYears;
  final double rating;
  final Color accentColor;
  final String branchName;

  String get expLabel =>
      '$experienceYears yr${experienceYears == 1 ? '' : 's'}';
}
