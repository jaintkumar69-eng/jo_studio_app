import 'package:flutter/material.dart';

class AppTextstyle {
  static const TextStyle h1 = TextStyle(fontSize: 26, fontWeight: FontWeight.w600);
  static const TextStyle h2 = TextStyle(fontSize: 22, fontWeight: FontWeight.w500);
  static const TextStyle h3 = TextStyle(fontSize: 18, fontWeight: FontWeight.w500);
  static const TextStyle bodyLarge = TextStyle(fontSize: 16, fontWeight: FontWeight.w400);
  static const TextStyle bodylage = TextStyle(fontSize: 16);
  static const TextStyle bodymedium = TextStyle(fontSize: 14);
  static const TextStyle bodysmall = TextStyle(fontSize: 12);
  static const TextStyle buttonmedium = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);
  static const TextStyle lablemedium = TextStyle(fontSize: 14);

  static TextStyle withColor(TextStyle style, Color color) =>
      style.copyWith(color: color);

  static TextStyle withWeight(TextStyle style, FontWeight weight) =>
      style.copyWith(fontWeight: weight);
}
