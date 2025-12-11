import 'package:flutter/material.dart';

class TutorialStep {
  final String title;
  final String content;
  final IconData image;
  final bool hasCopyButton;
  final bool hasDownloadButton;
  final String? copyText;
  final String? copyLabel;
  final String? downloadType;
  final String? downloadLabel;

  TutorialStep({
    required this.title,
    required this.content,
    required this.image,
    this.hasCopyButton = false,
    this.hasDownloadButton = false,
    this.copyText,
    this.copyLabel,
    this.downloadType,
    this.downloadLabel,
  });
}