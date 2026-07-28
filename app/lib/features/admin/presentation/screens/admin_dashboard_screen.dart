import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/admin/data/moderation_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(pendingReportsProvider);

    // S100 Floodlight Material — aurora + grain via ArenaScaffold.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'ARENA CONTROL CENTER',
          style: BrandTypography.display(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () => ref.invalidate(pendingReportsProvider),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: reportsAsync.when(
        data: (reports) => _buildBody(context, ref, reports),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, __) => Center(
          // Le `$e` brut affichait le toString() d'une exception (stack,
          // noms de tables) dans une console d'admin. Le détail part au log,
          // l'écran garde un message.
          child: Text(
            'common.error'.tr(),
            style: const TextStyle(color: AppColors.destructive),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<Map<String, dynamic>> reports,
  ) {
    if (reports.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 64, color: Colors.white10),
            SizedBox(height: 16),
            Text(
              'ARENA IS CLEAN • NO PENDING ALERTS',
              style: TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              _StatMiniBox(
                label: 'THREATS',
                value: '${reports.length}',
                color: AppColors.warning,
              ),
              const SizedBox(width: 12),
              const _StatMiniBox(
                label: 'SYSTEM',
                value: 'NOMINAL',
                color: AppColors.profit,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: reports.length,
            itemBuilder: (context, index) =>
                _ReportCard(report: reports[index]),
          ),
        ),
      ],
    );
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final targetId = report['target_id'];
    final targetType = report['target_type'];
    final reason = report['reason'].toString().toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.destructive.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.destructive.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  reason,
                  style: const TextStyle(
                    color: AppColors.destructive,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                'FROM: ${report['reporter']?['username'] ?? 'ANON'}',
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'TARGET: $targetType • $targetId',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAction(
                    context,
                    ref,
                    'delete_message',
                    'Confirmed violation',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.destructive,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    'common.delete'.tr().toUpperCase(),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleAction(
                    context,
                    ref,
                    'mute_user',
                    'Spamming/Toxicity',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text(
                    'MUTE',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppColors.mutedForeground,
                  size: 20,
                ),
                onPressed: () =>
                    _handleAction(context, ref, 'dismiss', 'False report'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    WidgetRef ref,
    String action,
    String reason,
  ) async {
    try {
      await ref.read(moderationRepositoryProvider).executeAction(
            targetType: report['target_type'] as String? ?? 'unknown',
            targetId: report['target_id'] as String? ?? 'unknown',
            actionType: action,
            reason: reason,
          );
      ref.invalidate(pendingReportsProvider);
      if (context.mounted) {
        RivalaSnackbar.success(
          context,
          'ACTION EXECUTED: $action'.toUpperCase(),
        );
      }
    } on Exception catch (e) {
      if (context.mounted) {
        RivalaSnackbar.error(context, 'Error: $e');
      }
    }
  }
}

class _StatMiniBox extends StatelessWidget {
  const _StatMiniBox({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            value,
            style: BrandTypography.mono(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
