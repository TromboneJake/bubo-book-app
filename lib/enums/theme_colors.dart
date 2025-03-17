import 'package:flutter/material.dart';

enum ThemeColor {
  blue(Color(0xFF1d9bf0)),
  yellow(Color(0xFFffd400)),
  red(Color(0xFFf91880)),
  purple(Color(0xFF7856ff)),
  orange(Color(0xFFff7a00)),
  green(Color(0xFF00ba7c));

  final Color color;
  const ThemeColor(this.color);
}
