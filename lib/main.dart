import 'package:flutter/material.dart';
import 'app/app_initializer.dart';
import 'app/app.dart';

void main() async {
  await AppInitializer.initialize();
  runApp(const MyApp());
}