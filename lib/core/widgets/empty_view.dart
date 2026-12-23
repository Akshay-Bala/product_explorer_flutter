import 'package:flutter/material.dart';
import 'package:product_explorer/core/constants/app_colors.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 65,
            color: AppColors.mutedIcon,
          ),
          const SizedBox(height: 16),
          const Text(
            'No products available',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Please check again later.',
            style: TextStyle(color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}
