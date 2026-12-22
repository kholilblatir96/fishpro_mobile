import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/notification_model.dart';
import '../data/notifications_repository.dart';

/// AppBar notification bell with unread indicator and modal bottom sheet.
class NotificationsBellButton extends StatefulWidget {
  const NotificationsBellButton({
    super.key,
    required this.repository,
    this.circularStyle = false,
    this.onTap,
  });

  final NotificationsRepository repository;
  final bool circularStyle;
  final VoidCallback? onTap;

  @override
  State<NotificationsBellButton> createState() =>
      _NotificationsBellButtonState();
}

class _NotificationsBellButtonState extends State<NotificationsBellButton> {
  NotificationFeed _feed = const NotificationFeed.empty();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed({bool showLoader = false}) async {
    if (showLoader && mounted) {
      setState(() => _loading = true);
    }
    try {
      final result = await widget.repository.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _feed = result;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _openSheet() async {
    await _loadFeed(showLoader: _feed.items.isEmpty);
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _NotificationsSheet(
        initialFeed: _feed,
        initialLoading: _loading,
        onMarkRead: (item) async {
          if (item.isRead) return;
          final nextItems = _feed.items
              .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
              .toList();
          final nextUnread = (_feed.unreadCount - 1).clamp(0, 999);
          if (mounted) {
            setState(() {
              _feed = NotificationFeed(unreadCount: nextUnread, items: nextItems);
            });
          }
          try {
            final serverUnread = await widget.repository.markAsRead(item.id);
            if (mounted) {
              setState(() {
                _feed = NotificationFeed(
                  unreadCount: serverUnread,
                  items: nextItems,
                );
              });
            }
          } catch (_) {}
        },
        onMarkAllRead: () async {
          final nextItems =
              _feed.items.map((n) => n.copyWith(isRead: true)).toList();
          if (mounted) {
            setState(() {
              _feed = NotificationFeed(unreadCount: 0, items: nextItems);
            });
          }
          try {
            await widget.repository.markAllAsRead();
          } catch (_) {}
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unread = _feed.unreadCount;
    final bellIcon = Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(
          Icons.notifications_outlined,
          size: 21,
          color: AppColors.textPrimary,
        ),
        if (unread > 0)
          Positioned(
            right: widget.circularStyle ? -8 : -2,
            top: widget.circularStyle ? -8 : -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              decoration: BoxDecoration(
                color: AppTheme.criticalRed,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                unread > 9 ? '9+' : '$unread',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.circularStyle) {
      return Tooltip(
        message: 'Notifikasi',
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: widget.onTap ?? _openSheet,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(child: bellIcon),
            ),
          ),
        ),
      );
    }

    return IconButton(
      tooltip: 'Notifikasi',
      onPressed: widget.onTap ?? _openSheet,
      icon: bellIcon,
    );
  }
}

class _NotificationsSheet extends StatefulWidget {
  const _NotificationsSheet({
    required this.initialFeed,
    required this.initialLoading,
    required this.onMarkRead,
    required this.onMarkAllRead,
  });

  final NotificationFeed initialFeed;
  final bool initialLoading;
  final Future<void> Function(AppNotification item) onMarkRead;
  final Future<void> Function() onMarkAllRead;

  @override
  State<_NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<_NotificationsSheet> {
  late NotificationFeed _feed;
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _feed = widget.initialFeed;
  }

  IconData _iconFor(String category, String severity) {
    switch (category) {
      case 'catch':
        return Icons.set_meal_rounded;
      case 'quota':
        return severity == 'success'
            ? Icons.trending_up_rounded
            : Icons.warning_amber_rounded;
      case 'fleet':
        return Icons.directions_boat_rounded;
      case 'iot':
        return Icons.scale_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _colorFor(String severity) {
    switch (severity) {
      case 'critical':
        return AppTheme.criticalRed;
      case 'warning':
        return AppTheme.warningAmber;
      case 'success':
        return AppTheme.safeGreen;
      default:
        return AppTheme.primaryOcean;
    }
  }

  String _relativeTime(String isoDate) {
    if (isoDate.isEmpty) return '';
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return '';
    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final visible = _unreadOnly
        ? _feed.items.where((i) => !i.isRead).toList()
        : _feed.items;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
              child: Row(
                children: [
                  const Text(
                    'Notifikasi',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepSea,
                    ),
                  ),
                  if (_feed.unreadCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOcean.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_feed.unreadCount} baru',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryOcean,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_feed.unreadCount > 0)
                    TextButton(
                      onPressed: () async {
                        setState(() {
                          _feed = NotificationFeed(
                            unreadCount: 0,
                            items: _feed.items
                                .map((n) => n.copyWith(isRead: true))
                                .toList(),
                          );
                        });
                        await widget.onMarkAllRead();
                      },
                      child: const Text(
                        'Tandai dibaca',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: !_unreadOnly,
                    onSelected: (_) => setState(() => _unreadOnly = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Belum dibaca'),
                    selected: _unreadOnly,
                    onSelected: (_) => setState(() => _unreadOnly = true),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            Flexible(
              child: widget.initialLoading
                  ? const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : visible.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 32,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 36,
                                color: AppColors.border,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _unreadOnly
                                    ? 'Semua notifikasi sudah dibaca'
                                    : 'Belum ada notifikasi baru',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.deepSea,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Info tangkapan, kuota kapal, dan penugasan akan muncul di sini.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 4),
                          itemBuilder: (context, idx) {
                            final item = visible[idx];
                            final color = _colorFor(item.severity);
                            final timeText = _relativeTime(item.createdAt);

                            return Material(
                              color: item.isRead
                                  ? Colors.transparent
                                  : AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () async {
                                  if (!item.isRead) {
                                    setState(() {
                                      _feed = NotificationFeed(
                                        unreadCount:
                                            (_feed.unreadCount - 1).clamp(0, 999),
                                        items: _feed.items
                                            .map((n) => n.id == item.id
                                                ? n.copyWith(isRead: true)
                                                : n)
                                            .toList(),
                                      );
                                    });
                                    await widget.onMarkRead(item);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor:
                                            color.withValues(alpha: 0.12),
                                        child: Icon(
                                          _iconFor(item.category, item.severity),
                                          size: 18,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.title,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 13.5,
                                                      color: AppTheme.deepSea,
                                                    ),
                                                  ),
                                                ),
                                                if (!item.isRead)
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color:
                                                          AppTheme.primaryOcean,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              item.message,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            if (timeText.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                timeText,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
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
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
