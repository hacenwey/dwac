import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/notification.dart';
import '../../models/user_role.dart';
import '../../providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.notifications)),
        body: const SizedBox(),
      );
    }
    final store = FirebaseService.instance;
    return Scaffold(
      appBar: AppBar(title: Text(t.notifications)),
      body: StreamBuilder<List<AppNotification>>(
        stream: store.notificationsStream,
        initialData: store.getNotifications(),
        builder: (context, snap) {
          final mine = (snap.data ?? [])
              .where((n) => n.userId == user.id)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (mine.isEmpty) {
            return EmptyState(
              icon: Icons.notifications_off_outlined,
              message: t.noNotifications,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: mine.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (_, i) => _NotifTile(notif: mine[i], userRole: user.role),
          );
        },
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  final UserRole userRole;
  const _NotifTile({required this.notif, required this.userRole});

  IconData _iconFor() {
    switch (notif.kind) {
      case NotifKind.requestCreated:
        return Icons.assignment_outlined;
      case NotifKind.responseReceived:
        return Icons.reply_outlined;
      case NotifKind.responseValidated:
        return Icons.verified_outlined;
      case NotifKind.info:
        return Icons.info_outline;
    }
  }

  String? _routeFor() {
    if (notif.linkRequestId == null) return null;
    switch (userRole) {
      case UserRole.customer:
        return '/customer/request/${notif.linkRequestId}';
      case UserRole.pharmacy:
        return '/pharmacy/respond/${notif.linkRequestId}';
      case UserRole.admin:
        return '/admin/request/${notif.linkRequestId}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final df = DateFormat.yMd(Localizations.localeOf(context).languageCode)
        .add_Hm();
    return Card(
      color: notif.read
          ? null
          : scheme.primaryContainer.withValues(alpha: 0.4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          child: Icon(_iconFor(), size: 20),
        ),
        title: Text(notif.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(notif.body),
            const SizedBox(height: 4),
            Text(df.format(notif.createdAt),
                style:
                    TextStyle(color: scheme.onSurfaceVariant, fontSize: 11)),
          ],
        ),
        isThreeLine: true,
        onTap: () async {
          await FirebaseService.instance.markNotificationRead(notif.id);
          final route = _routeFor();
          if (route != null && context.mounted) {
            context.push(route);
          }
        },
      ),
    );
  }
}
