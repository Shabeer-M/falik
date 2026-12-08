import 'package:flutter/material.dart';

IconData productIcon(String productId) => switch (productId) {
  'headphones' => Icons.headphones_outlined,
  'bottle' => Icons.water_drop_outlined,
  'lamp' => Icons.light_outlined,
  'notebook' => Icons.menu_book_outlined,
  'speaker' => Icons.speaker_outlined,
  _ => Icons.inventory_2_outlined,
};
