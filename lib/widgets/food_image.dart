import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';

/// Network image with a spinner while loading and a food icon if it fails.
class FoodImage extends StatelessWidget {
  final String url;
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const FoodImage({
    super.key,
    required this.url,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = BorderRadius.zero,
  });

  Widget _placeholder() => Container(
    height: height,
    width: width,
    color: AppColors.accent.withValues(alpha: 0.4),
    child: const Icon(Icons.fastfood, size: 40, color: AppColors.secondary),
  );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? _placeholder()
          : Image.network(
              url,
              height: height,
              width: width,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  height: height,
                  width: width,
                  color: AppColors.accent.withValues(alpha: 0.25),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stack) {
                debugPrint('Image failed to load: $url  ($error)');
                return _placeholder();
              },
            ),
    );
  }
}
