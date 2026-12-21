import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/order_record.dart';
import '../notifications_screen.dart';
import '../services/marketplace_logic.dart';
import '../services/user_preferences.dart';

/// Notification bell with a live unread-count badge.
///
/// Counts order notifications for the signed-in user (orders they placed +
/// orders on their listings) created after they last opened Notifications.
/// Guests see a plain bell with no badge. This is in-app only; phone push
/// notifications (FCM) are not set up.
class NotificationBellButton extends StatefulWidget {
  /// True on the navy Home header, false on light surfaces (Profile row).
  final bool onDark;

  const NotificationBellButton({super.key, this.onDark = true});

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  DateTime? _lastSeen;
  String? _lastSeenUid;
  bool _lastSeenLoaded = false;

  Stream<List<OrderRecord>> _ordersFor(String field, String uid) {
    return FirebaseFirestore.instance
        .collection('orders')
        .where(field, isEqualTo: uid)
        .snapshots()
        .map(
          (s) => s.docs
              .map((d) => OrderRecord.fromMap(d.data(), id: d.id))
              .toList(),
        );
  }

  Future<void> _loadLastSeen(String uid) async {
    final seen = await UserPreferences.getNotificationsLastSeen(uid);
    if (!mounted) return;
    setState(() {
      _lastSeen = seen;
      _lastSeenUid = uid;
      _lastSeenLoaded = true;
    });
  }

  Future<void> _open(User? user) async {
    if (user != null) {
      final now = DateTime.now();
      await UserPreferences.saveNotificationsLastSeen(user.uid, now);
      if (mounted) {
        setState(() {
          _lastSeen = now;
          _lastSeenUid = user.uid;
          _lastSeenLoaded = true;
        });
      }
    }
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  Widget _bell(User? user, int count) {
    return Container(
      decoration: BoxDecoration(
        color: widget.onDark
            ? Colors.white.withValues(alpha: 0.12)
            : const Color(0xFF173B63).withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: widget.onDark
              ? Colors.white.withValues(alpha: 0.2)
              : const Color(0xFF173B63).withValues(alpha: 0.15),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          IconButton(
            icon: Icon(
              Icons.notifications_none_rounded,
              color: widget.onDark ? Colors.white : const Color(0xFF173B63),
              size: 19,
            ),
            tooltip: 'Notifications',
            onPressed: () => _open(user),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
          ),
          if (count > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                constraints: const BoxConstraints(minWidth: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: Text(
                  MarketplaceLogic.badgeLabel(count),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data ?? FirebaseAuth.instance.currentUser;
        if (user == null) return _bell(null, 0);
        if (!_lastSeenLoaded || _lastSeenUid != user.uid) {
          // Load once per account; badge appears when it resolves.
          _loadLastSeen(user.uid);
        }
        return StreamBuilder<List<OrderRecord>>(
          stream: _ordersFor('buyerUserId', user.uid),
          builder: (context, buyerSnap) {
            return StreamBuilder<List<OrderRecord>>(
              stream: _ordersFor('sellerUserId', user.uid),
              builder: (context, sellerSnap) {
                final times = <DateTime?>[
                  for (final o in buyerSnap.data ?? const <OrderRecord>[])
                    o.createdAt,
                  for (final o in sellerSnap.data ?? const <OrderRecord>[])
                    o.createdAt,
                ];
                final count = _lastSeenLoaded
                    ? MarketplaceLogic.unreadNotificationCount(times, _lastSeen)
                    : 0;
                return _bell(user, count);
              },
            );
          },
        );
      },
    );
  }
}
