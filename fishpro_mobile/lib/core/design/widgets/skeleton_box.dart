import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_radius.dart';

/// Pulsing placeholder block used for skeleton loading states.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 14,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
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
      builder: (context, _) {
        final color = Color.lerp(
          const Color(0xFFE5E9F0),
          const Color(0xFFF1F5F9),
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

/// Skeleton layout matching the Owner/Captain dashboard structure.
class DashboardSkeletonView extends StatelessWidget {
  const DashboardSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(
                  height: 52,
                  borderRadius: AppRadius.field,
                ),
                const SizedBox(height: 12),
                const SkeletonBox(
                  height: 148,
                  borderRadius: AppRadius.hero,
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final cols = width >= 900 ? 4 : 2;
                    final itemWidth = (width - 12 * (cols - 1)) / cols;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var i = 0; i < 4; i++)
                          SizedBox(
                            width: itemWidth,
                            child: const _KpiSkeletonCard(),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 140, height: 22, borderRadius: 8),
                    SkeletonBox(
                      width: 72,
                      height: 28,
                      borderRadius: AppRadius.button,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final cols = width >= 680
                        ? 3
                        : width >= 440
                            ? 2
                            : 1;
                    final itemWidth = (width - 14 * (cols - 1)) / cols;
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (var i = 0; i < 2; i++)
                          SizedBox(
                            width: itemWidth,
                            child: const _ShipSkeletonCard(),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiSkeletonCard extends StatelessWidget {
  const _KpiSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 48, height: 48, borderRadius: AppRadius.kpiIcon),
          SizedBox(height: 10),
          SkeletonBox(width: 90, height: 12, borderRadius: 6),
          SizedBox(height: 6),
          SkeletonBox(width: 110, height: 22, borderRadius: 8),
          SizedBox(height: 6),
          SkeletonBox(width: 80, height: 12, borderRadius: 6),
        ],
      ),
    );
  }
}

class _ShipSkeletonCard extends StatelessWidget {
  const _ShipSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 132, borderRadius: 0),
          Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 16, borderRadius: 6),
                SizedBox(height: 6),
                SkeletonBox(width: 100, height: 12, borderRadius: 6),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SkeletonBox(width: 64, height: 12, borderRadius: 6),
                    SkeletonBox(
                      width: 46,
                      height: 26,
                      borderRadius: AppRadius.button,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton layout matching [NotificationsTabView].
class NotificationsSkeletonView extends StatelessWidget {
  const NotificationsSkeletonView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(
                  height: 58,
                  borderRadius: AppRadius.button,
                ),
                const SizedBox(height: 12),
                const SkeletonBox(
                  height: 50,
                  borderRadius: AppRadius.button,
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < 3; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 48, height: 48, borderRadius: 16),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(
                                width: 170,
                                height: 16,
                                borderRadius: 6,
                              ),
                              SizedBox(height: 8),
                              SkeletonBox(height: 13, borderRadius: 6),
                              SizedBox(height: 6),
                              SkeletonBox(
                                width: 90,
                                height: 12,
                                borderRadius: 6,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
