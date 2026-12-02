import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/empty_state.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/loading_widget.dart';

class MyHistoryPage extends ConsumerWidget {
  const MyHistoryPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case AppConstants.statusValidated:
        return AppTheme.successColor;
      case AppConstants.statusRejected:
        return AppTheme.errorColor;
      default:
        return AppTheme.warningColor;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case AppConstants.statusValidated:
        return 'Validado';
      case AppConstants.statusRejected:
        return 'Rechazado';
      default:
        return 'Pendiente';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(attendanceProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(attendanceProvider.notifier).loadMyAttendances(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SummaryCard(
              validatedTalks: state.totalValidatedTalks,
              validatedHours: state.totalValidatedHours,
              pendingSyncCount: state.pendingSyncCount,
              isOnline: state.isOnline,
              onSyncPressed: () async {
                final count = await ref
                    .read(attendanceProvider.notifier)
                    .syncPending(silent: false);
                if (!context.mounted) return;
                final err = ref.read(attendanceProvider).errorMessage;
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(err),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        count > 0
                            ? 'Se sincronizaron $count registro(s)'
                            : 'Todo está sincronizado',
                      ),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Historial de Asistencias',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (state.isLoading && state.myAttendances.isEmpty)
              const LoadingWidget()
            else if (state.myAttendances.isEmpty)
              const EmptyState(
                icon: Icons.history_toggle_off_outlined,
                title: 'Aún no tienes asistencias',
                subtitle:
                    'Escanea el código QR de una charla o adjunta un comprobante en el catálogo.',
              )
            else
              ...state.myAttendances.map(
                (item) => _AttendanceTile(
                  attendance: item,
                  statusColor: _statusColor(item.status),
                  statusLabel: _statusLabel(item.status),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int validatedTalks;
  final double validatedHours;
  final int pendingSyncCount;
  final bool isOnline;
  final VoidCallback onSyncPressed;

  const _SummaryCard({
    required this.validatedTalks,
    required this.validatedHours,
    required this.pendingSyncCount,
    required this.isOnline,
    required this.onSyncPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, Color(0xFF243B53)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Progreso Académico',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricBlock(
                  value: '$validatedTalks',
                  label: 'Charlas validadas',
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  value: '${validatedHours.toStringAsFixed(1)} h',
                  label: 'Horas acumuladas',
                ),
              ),
            ],
          ),
          if (pendingSyncCount > 0) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$pendingSyncCount registro(s) pendiente(s) de sincronizar',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: onSyncPressed,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.amberAccent,
                    ),
                    child: Text(isOnline ? 'Sincronizar' : 'Sin red'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String value;
  final String label;

  const _MetricBlock({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  final Attendance attendance;
  final Color statusColor;
  final String statusLabel;

  const _AttendanceTile({
    required this.attendance,
    required this.statusColor,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    attendance.talkTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${attendance.talkArea} • ${attendance.talkHours.toStringAsFixed(1)} h',
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  attendance.method == AppConstants.methodQr
                      ? Icons.qr_code_2
                      : Icons.attach_file,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  attendance.method == AppConstants.methodQr
                      ? 'Vía QR'
                      : 'Comprobante: ${attendance.voucherName ?? "Adjunto"}',
                  style: TextStyle(color: Colors.grey[700], fontSize: 12),
                ),
                const Spacer(),
                Icon(
                  attendance.isSynced ? Icons.cloud_done_outlined : Icons.cloud_off,
                  size: 15,
                  color: attendance.isSynced
                      ? AppTheme.successColor
                      : AppTheme.warningColor,
                ),
                const SizedBox(width: 4),
                Text(
                  attendance.isSynced ? 'Sincronizado' : 'Caché local',
                  style: TextStyle(
                    fontSize: 11,
                    color: attendance.isSynced
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppDateUtils.formatDateTime(attendance.timestamp),
              style: TextStyle(color: Colors.grey[500], fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
