import 'package:flutter/material.dart';

import '../../domain/visit.dart';
import 'status_badges.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({
    super.key,
    required this.visit,
    required this.isSyncing,
    required this.onRetry,
  });

  final Visit visit;
  final bool isSyncing;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final synced = visit.status == VisitSyncStatus.synced;
    final initial = visit.shopName.trim().isNotEmpty
        ? visit.shopName.trim()[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xffe4ece9)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShopAvatar(initial: initial, outcome: visit.outcome),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              visit.shopName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: Color(0xff13221e),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatTime(visit.createdAt),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      OutcomeBadge(outcome: visit.outcome),
                    ],
                  ),
                ),
              ],
            ),
            if (visit.note.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                visit.note,
                style: const TextStyle(
                  color: Color(0xff4b5c57),
                  height: 1.35,
                  fontSize: 13.5,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                SyncStatusChip(synced: synced),
                const Spacer(),
                if (!synced)
                  OutlinedButton.icon(
                    onPressed: isSyncing ? null : onRetry,
                    icon: isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh, size: 16),
                    label: Text(isSyncing ? 'Syncing…' : 'Retry'),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      side: const BorderSide(color: Color(0xffd0dcd8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    final time = TimeOfDay.fromDateTime(date);
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _ShopAvatar extends StatelessWidget {
  const _ShopAvatar({required this.initial, required this.outcome});

  final String initial;
  final VisitOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final color = switch (outcome) {
      VisitOutcome.interested => const Color(0xff176b5b),
      VisitOutcome.followUpRequired => const Color(0xff2b6cb0),
      VisitOutcome.notInterested => const Color(0xff6b7b76),
    };
    return CircleAvatar(
      radius: 20,
      backgroundColor: color,
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }
}
