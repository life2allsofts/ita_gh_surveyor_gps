import 'package:flutter/material.dart';
import 'package:ita_gh_surveyor_gps/utils/colors.dart';

class MapControls extends StatelessWidget {
  const MapControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FloatingActionButton.small(
          heroTag: 'zoom_in',
          onPressed: () {},
          backgroundColor: Colors.white,
          foregroundColor: AppColors.darkRed,
          child: const Icon(Icons.add),
        ),
        const SizedBox(height: 8),
        FloatingActionButton.small(
          heroTag: 'zoom_out',
          onPressed: () {},
          backgroundColor: Colors.white,
          foregroundColor: AppColors.darkRed,
          child: const Icon(Icons.remove),
        ),
        const SizedBox(height: 16),
        FloatingActionButton.small(
          heroTag: 'my_location',
          onPressed: () {},
          backgroundColor: AppColors.darkRed,
          foregroundColor: Colors.white,
          child: const Icon(Icons.my_location),
        ),
      ],
    );
  }
}