import 'package:flutter/material.dart';

/// Non-web fallback: shows a static map placeholder.
Widget buildMapEmbed(String url, {double height = 420}) {
  return Container(
    height: height,
    width: double.infinity,
    color: const Color(0xFF1B1815),
    alignment: Alignment.center,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on_rounded, color: Color(0xFFC6A15B), size: 40),
        SizedBox(height: 8),
        Text(
          '18 Rue Saint-Honoré, 75001 Paris',
          style: TextStyle(color: Color(0xFFF8F4EC), fontSize: 13),
        ),
      ],
    ),
  );
}
