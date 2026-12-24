import 'package:flutter/material.dart';

class Plan {
  final String id;
  final double acres;
  final double squareMeters;
  final int rooms;
  final int floors;
  final String buildingType;
  final double buildingFootprint;
  final double remainingSpace;
  final DateTime createdAt;

  Plan({
    required this.id,
    required this.acres,
    required this.squareMeters,
    required this.rooms,
    required this.floors,
    required this.buildingType,
    required this.buildingFootprint,
    required this.remainingSpace,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'acres': acres,
      'squareMeters': squareMeters,
      'rooms': rooms,
      'floors': floors,
      'buildingType': buildingType,
      'buildingFootprint': buildingFootprint,
      'remainingSpace': remainingSpace,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Plan.fromMap(Map<String, dynamic> map) {
    return Plan(
      id: map['id'] as String,
      acres: (map['acres'] as num).toDouble(),
      squareMeters: (map['squareMeters'] as num).toDouble(),
      rooms: map['rooms'] as int,
      floors: map['floors'] as int,
      buildingType: map['buildingType'] as String,
      buildingFootprint: (map['buildingFootprint'] as num).toDouble(),
      remainingSpace: (map['remainingSpace'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

class RoomSize {
  final String name;
  final double width;
  final double height;
  final double area;

  RoomSize({
    required this.name,
    required this.width,
    required this.height,
  }) : area = width * height;
}
