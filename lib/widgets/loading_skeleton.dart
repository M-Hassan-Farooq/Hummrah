import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Subtle animated skeleton placeholder for loading states.
class LoadingSkeleton extends StatefulWidget {
  const LoadingSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<LoadingSkeleton> createState() => _LoadingSkeletonState();
}

class _LoadingSkeletonState extends State<LoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final color = Color.lerp(
          AppColors.softSurface,
          AppColors.accent.withValues(alpha: 0.65),
          _controller.value,
        );
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Skeleton list matching RideCard proportions for search & ride lists.
class RideListSkeleton extends StatelessWidget {
  const RideListSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading rides',
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.horizontalPadding,
          vertical: AppTheme.space12,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppTheme.space12),
        itemBuilder: (_, __) => Container(
          padding: const EdgeInsets.all(AppTheme.space16),
          decoration: BoxDecoration(
            color: AppColors.softSurface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(color: AppColors.accent),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LoadingSkeleton(width: 170, height: 18),
                  LoadingSkeleton(width: 68, height: 22),
                ],
              ),
              SizedBox(height: AppTheme.space8),
              LoadingSkeleton(width: 140, height: 16),
              SizedBox(height: AppTheme.space16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LoadingSkeleton(width: 120, height: 14),
                  LoadingSkeleton(width: 84, height: 24, borderRadius: 99),
                ],
              ),
              SizedBox(height: AppTheme.space12),
              Row(
                children: [
                  LoadingSkeleton(width: 26, height: 26, borderRadius: 99),
                  SizedBox(width: AppTheme.space8),
                  LoadingSkeleton(width: 110, height: 14),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton list for chat or notification rows.
class RowListSkeleton extends StatelessWidget {
  const RowListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading items',
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.horizontalPadding,
          vertical: AppTheme.space12,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppTheme.space12),
        itemBuilder: (_, __) => Container(
          padding: const EdgeInsets.all(AppTheme.space16),
          decoration: BoxDecoration(
            color: AppColors.softSurface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            border: Border.all(color: AppColors.accent),
          ),
          child: const Row(
            children: [
              LoadingSkeleton(width: 44, height: 44, borderRadius: 99),
              SizedBox(width: AppTheme.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoadingSkeleton(width: 150, height: 16),
                    SizedBox(height: AppTheme.space8),
                    LoadingSkeleton(width: 210, height: 13),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
