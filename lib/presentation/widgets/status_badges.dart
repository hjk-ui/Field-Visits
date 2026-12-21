import 'package:flutter/material.dart';

import '../../domain/visit.dart';

String outcomeLabel(VisitOutcome outcome) => switch (outcome) {
  VisitOutcome.interested => 'Interested',
  VisitOutcome.notInterested => 'Not Interested',
  VisitOutcome.followUpRequired => 'Follow-up Required',
};

class NetworkPill extends StatelessWidget {
  const NetworkPill({super.key, required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final bg = online ? const Color(0xffe5f3ec) : const Color(0xffffeee4);
    final fg = online ? const Color(0xff16734f) : const Color(0xffa35120);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            online ? 'Online' : 'Offline',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key, required this.synced});

  final bool synced;

  @override
  Widget build(BuildContext context) {
    final bg = synced ? const Color(0xffe5f3ec) : const Color(0xfffff1d7);
    final fg = synced ? const Color(0xff16734f) : const Color(0xff996414);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            synced ? Icons.check_circle : Icons.schedule,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            synced ? 'Synced' : 'Pending',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class OutcomeBadge extends StatelessWidget {
  const OutcomeBadge({super.key, required this.outcome});

  final VisitOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (outcome) {
      VisitOutcome.interested => (
        const Color(0xffe5f3ec),
        const Color(0xff16734f),
      ),
      VisitOutcome.followUpRequired => (
        const Color(0xffe4effa),
        const Color(0xff1b5e9a),
      ),
      VisitOutcome.notInterested => (
        const Color(0xffeceff1),
        const Color(0xff526068),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        outcomeLabel(outcome),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
