import 'package:flutter/material.dart';

import '../../controller/home_controller.dart';
import '../../helper_functions/app_theme.dart';
import 'home_screen.dart';

class AllFeaturesScreen extends StatelessWidget {
  final HomeController controller;

  const AllFeaturesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Features"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: .8,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = controller.features[index];
                  return FeatureTile(
                    title: item.title,
                    icon: item.icon,
                    onTap: () => controller.onFeatureTap(item),
                  );
                },
                childCount: controller.features.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
