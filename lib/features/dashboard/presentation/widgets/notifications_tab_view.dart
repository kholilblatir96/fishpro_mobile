import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../../core/design/widgets/skeleton_box.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../widgets/dashboard_widgets.dart';

/// Redesigned Notifications tab matching the reference layout:
/// - Pill top header with back button, unread count subtitle, and "Tandai dibaca" pill CTA
/// - 2-tab segmented filter ("Semua" / "Belum dibaca")
/// - Cards with rounded-square icon badge and top-right unread dot
class NotificationsTabView extends StatefulWidget {
  const NotificationsTabView({
    super.key,
    required this.repository,
    this.onUnreadChanged,
    this.onBack,
  });

  final NotificationsRepository? repository;
  final ValueChanged<int>? onUnreadChanged;
  final VoidCallback? onBack;

  @override
  State<NotificationsTabView> createState() => _NotificationsTabViewState();
}

class _NotificationsTabViewState extends State<NotificationsTabView> {
  NotificationFeed _feed = const NotificationFeed.empty();
  bool _loading = true;
  bool _unreadOnly = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = widget.repository;
    if (repo == null) {
      setState(() {
        _loading = false;
        _feed = const NotificationFeed.empty();
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await repo.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _feed = result;
        _loading = false;
      });
      widget.onUnreadChanged?.call(result.unreadCount);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _markRead(AppNotification item) async {
    if (item.isRead || widget.repository == null) return;
    final nextItems = _feed.items
        .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
        .toList();
    final nextUnread = (_feed.unreadCount - 1).clamp(0, 999);
    setState(() {
      _feed = NotificationFeed(unreadCount: nextUnread, items: nextItems);
    });
    widget.onUnreadChanged?.call(nextUnread);
    try {
      final serverUnread = await widget.repository!.markAsRead(item.id);
      if (!mounted) return;
      setState(() {
        _feed = NotificationFeed(unreadCount: serverUnread, items: nextItems);
      });
      widget.onUnreadChanged?.call(serverUnread);
    } catch (_) {}
  }

  Future<void> _markAllRead() async {
    if (widget.repository == null || _feed.unreadCount == 0) return;
    final nextItems = _feed.items.map((n) => n.copyWith(isRead: true)).toList();
    setState(() {
      _feed = NotificationFeed(unreadCount: 0, items: nextItems);
    });
    widget.onUnreadChanged?.call(0);
    try {
      await widget.repository!.markAllAsRead();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const NotificationsSkeletonView();
    }
    if (_error != null) {
      return DashboardErrorView(message: _error!, onRetry: _load);
    }

    final visibleItems = _unreadOnly
        ? _feed.items.where((i) => !i.isRead).toList()
        : _feed.items;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NotificationsHeaderPill(
                    unreadCount: _feed.unreadCount,
                    onBack: widget.onBack,
                    onMarkAllRead: _markAllRead,
                  ),
                  const SizedBox(height: 12),
                  _NotificationsSegmentedBar(
                    totalCount: _feed.items.length,
                    unreadCount: _feed.unreadCount,
                    unreadOnly: _unreadOnly,
                    onChanged: (v) => setState(() => _unreadOnly = v),
                  ),
                  const SizedBox(height: 14),
                  if (visibleItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _unreadOnly
                                ? 'Tidak ada notifikasi yang belum dibaca.'
                                : 'Belum ada notifikasi.',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final item in visibleItems) ...[
                      _NotificationCard(
                        item: item,
                        onTap: () => _markRead(item),
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsHeaderPill extends StatelessWidget {
  const _NotificationsHeaderPill({
    required this.unreadCount,
    this.onBack,
    required this.onMarkAllRead,
  });

  final int unreadCount;
  final VoidCallback? onBack;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onBack,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 24,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ] else
            const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  unreadCount > 0
                      ? '$unreadCount belum dibaca'
                      : 'Semua sudah dibaca',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: unreadCount > 0
                ? AppColors.darkChip
                : AppColors.darkChip.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: InkWell(
              onTap: unreadCount > 0 ? onMarkAllRead : null,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                child: Text(
                  'Tandai dibaca',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsSegmentedBar extends StatelessWidget {
  const _NotificationsSegmentedBar({
    required this.totalCount,
    required this.unreadCount,
    required this.unreadOnly,
    required this.onChanged,
  });

  final int totalCount;
  final int unreadCount;
  final bool unreadOnly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentOption(
              label: 'Semua',
              count: totalCount,
              selected: !unreadOnly,
              onTap: () => onChanged(false),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _SegmentOption(
              label: 'Belum dibaca',
              count: unreadCount,
              selected: unreadOnly,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.darkChip : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                child: Text(label),
              ),
              const SizedBox(width: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.72)
                      : AppColors.textSecondary,
                ),
                child: Text('$count'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  final AppNotification item;
  final VoidCallback onTap;

  IconData _iconFor(AppNotification n) {
    final cat = n.category.toLowerCase();
    if (cat.contains('ship') || cat.contains('kapal')) {
      return Icons.directions_boat_filled_rounded;
    }
    if (cat.contains('quota') || cat.contains('kuota')) {
      return Icons.pie_chart_rounded;
    }
    if (n.isRead) return Icons.check_rounded;
    return Icons.notifications_active_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final iconBg = item.isRead ? AppColors.darkChip : AppColors.accent;

    return Material(
      color: item.isRead ? AppColors.background : AppColors.accentSoft,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_iconFor(item), size: 22, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 9,
                            height: 9,
                            margin: const EdgeInsets.only(top: 5, left: 8),
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    if (item.message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (item.createdAt.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        DashboardFormatters.shortDate(item.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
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
