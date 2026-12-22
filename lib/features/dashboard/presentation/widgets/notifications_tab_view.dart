import 'package:flutter/material.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_radius.dart';
import '../../../notifications/data/models/notification_model.dart';
import '../../../notifications/data/notifications_repository.dart';
import '../widgets/dashboard_widgets.dart';

/// Full-page notifications tab matching `preview.html` Notifikasi view.
class NotificationsTabView extends StatefulWidget {
  const NotificationsTabView({
    super.key,
    required this.repository,
    this.onUnreadChanged,
  });

  final NotificationsRepository? repository;
  final ValueChanged<int>? onUnreadChanged;

  @override
  State<NotificationsTabView> createState() => _NotificationsTabViewState();
}

class _NotificationsTabViewState extends State<NotificationsTabView> {
  NotificationFeed _feed = const NotificationFeed.empty();
  bool _loading = true;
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
    if (widget.repository == null) return;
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
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return DashboardErrorView(message: _error!, onRetry: _load);
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Notifikasi',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (_feed.unreadCount > 0)
                        TextButton(
                          onPressed: _markAllRead,
                          child: const Text('Tandai semua dibaca'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_feed.items.isEmpty)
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
                      child: const Column(
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada notifikasi.',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final item in _feed.items) ...[
                      _NotificationCard(
                        item: item,
                        onTap: () => _markRead(item),
                      ),
                      const SizedBox(height: 10),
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

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
              if (!item.isRead)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6, right: 10),
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            item.isRead ? FontWeight.w600 : FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (item.message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontSize: 13.5,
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
