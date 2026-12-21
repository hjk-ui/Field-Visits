import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/visits_controller.dart';
import '../domain/visit.dart';
import 'add_visit_screen.dart';
import 'widgets/status_badges.dart';
import 'widgets/summary_header.dart';
import 'widgets/visit_card.dart';

enum _VisitFilter { all, pending, synced }

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  _VisitFilter _filter = _VisitFilter.all;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool>>(connectivityProvider, (previous, next) {
      final wasOnline = previous?.valueOrNull ?? false;
      final isOnline = next.valueOrNull ?? false;
      if (!wasOnline && isOnline) {
        ref.read(visitsProvider.notifier).syncPending();
      }
    });

    final visitsState = ref.watch(visitsProvider);
    final controller = ref.read(visitsProvider.notifier);
    final online = ref.watch(connectivityProvider).valueOrNull ?? true;

    final now = DateTime.now();
    final today = (visitsState.valueOrNull ?? []).where((v) {
      final d = v.createdAt;
      return now.year == d.year && now.month == d.month && now.day == d.day;
    }).toList();

    final syncedCount = today
        .where((v) => v.status == VisitSyncStatus.synced)
        .length;
    final pendingCount = today.length - syncedCount;

    final filtered = switch (_filter) {
      _VisitFilter.all => today,
      _VisitFilter.pending =>
        today.where((v) => v.status == VisitSyncStatus.pending).toList(),
      _VisitFilter.synced =>
        today.where((v) => v.status == VisitSyncStatus.synced).toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Field Visits',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: NetworkPill(online: online)),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _handleSync(online: online),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              TodaySummaryCard(
                total: today.length,
                synced: syncedCount,
                pending: pendingCount,
                isSyncing: controller.isAnySyncing,
                onSyncAll: () => _handleSync(online: online),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('All', _VisitFilter.all),
                  _buildFilterChip('Pending', _VisitFilter.pending),
                  _buildFilterChip('Synced', _VisitFilter.synced),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                _EmptyState(isFilteredEmpty: today.isNotEmpty)
              else
                ...filtered.map(
                  (visit) => VisitCard(
                    visit: visit,
                    isSyncing: controller.isSyncing(visit.id),
                    onRetry: () => _handleSync(onlyId: visit.id, online: online),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AddVisitScreen())),
        backgroundColor: const Color(0xff176b5b),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Visit'),
      ),
    );
  }

  Widget _buildFilterChip(String label, _VisitFilter value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: const Color(0xff176b5b),
      backgroundColor: Colors.white,
      side: BorderSide(
        color: selected ? const Color(0xff176b5b) : const Color(0xffd6e0dc),
      ),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : const Color(0xff344540),
      ),
    );
  }

  Future<void> _handleSync({String? onlyId, required bool online}) async {
    if (!online) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Offline — visit stays saved locally until online.'),
          ),
        );
      return;
    }

    final result = await ref
        .read(visitsProvider.notifier)
        .syncPending(onlyId: onlyId);

    if (!mounted || !result.hasFailures) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${result.failedCount} ${result.failedCount == 1 ? 'visit' : 'visits'} failed to sync. Tap Retry to try again.',
          ),
        ),
      );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isFilteredEmpty});

  final bool isFilteredEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xffe4ece9)),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: Color(0xffe9f3ef),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Color(0xff176b5b),
              size: 29,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isFilteredEmpty ? 'No matching visits' : 'No visits yet today',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 6),
          Text(
            isFilteredEmpty
                ? 'Try switching filters to view your other visits.'
                : 'Your shop visits will appear here. Add your first visit to get started.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }
}
