import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/attendance/domain/entities/attendance.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/empty_state.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/loading_widget.dart';

class AttendanceReportPage extends ConsumerStatefulWidget {
  final String? talkId;
  final String? talkTitle;

  const AttendanceReportPage({
    super.key,
    this.talkId,
    this.talkTitle,
  });

  @override
  ConsumerState<AttendanceReportPage> createState() =>
      _AttendanceReportPageState();
}

class _AttendanceReportPageState extends ConsumerState<AttendanceReportPage> {
  String _statusFilter = 'todos';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(attendanceProvider.notifier).loadReport(talkId: widget.talkId);
    });
  }

  void _previewVoucher(Attendance item) {
    final path = item.voucherPath;
    final isImage = path != null &&
        (path.toLowerCase().endsWith('.png') ||
            path.toLowerCase().endsWith('.jpg') ||
            path.toLowerCase().endsWith('.jpeg'));

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Comprobante de ${item.studentName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Archivo: ${item.voucherName ?? "Sin nombre"}'),
            if (item.notes != null && item.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Observación: ${item.notes}'),
            ],
            const SizedBox(height: 12),
            if (isImage && File(path).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(path),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf, color: AppTheme.errorColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.voucherName ?? 'Documento adjunto',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(attendanceProvider);
    final filtered = state.reportAttendances.where((a) {
      if (_statusFilter == 'todos') return true;
      return a.status == _statusFilter;
    }).toList();

    final body = Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterChipItem(
                  label: 'Todos (${state.reportAttendances.length})',
                  selected: _statusFilter == 'todos',
                  onTap: () => setState(() => _statusFilter = 'todos'),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Pendientes',
                  selected: _statusFilter == AppConstants.statusPending,
                  onTap: () => setState(
                    () => _statusFilter = AppConstants.statusPending,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Validados',
                  selected: _statusFilter == AppConstants.statusValidated,
                  onTap: () => setState(
                    () => _statusFilter = AppConstants.statusValidated,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterChipItem(
                  label: 'Rechazados',
                  selected: _statusFilter == AppConstants.statusRejected,
                  onTap: () => setState(
                    () => _statusFilter = AppConstants.statusRejected,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: state.isLoading && state.reportAttendances.isEmpty
              ? const LoadingWidget()
              : filtered.isEmpty
                  ? const EmptyState(
                      icon: Icons.assignment_outlined,
                      title: 'Sin registros de asistencia',
                      subtitle:
                          'Los estudiantes aparecerán aquí cuando escaneen el QR o envíen comprobantes.',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref
                          .read(attendanceProvider.notifier)
                          .loadReport(talkId: widget.talkId),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return _ReportCard(
                            attendance: item,
                            onPreviewVoucher: item.voucherPath != null
                                ? () => _previewVoucher(item)
                                : null,
                            onApprove: () => ref
                                .read(attendanceProvider.notifier)
                                .updateValidationStatus(
                                  attendanceId: item.id,
                                  newStatus: AppConstants.statusValidated,
                                  filterTalkId: widget.talkId,
                                ),
                            onReject: () => ref
                                .read(attendanceProvider.notifier)
                                .updateValidationStatus(
                                  attendanceId: item.id,
                                  newStatus: AppConstants.statusRejected,
                                  filterTalkId: widget.talkId,
                                ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );

    if (widget.talkId != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.talkTitle ?? 'Reporte de Asistencia'),
        ),
        body: body,
      );
    }

    return Scaffold(body: body);
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final Attendance attendance;
  final VoidCallback? onPreviewVoucher;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ReportCard({
    required this.attendance,
    this.onPreviewVoucher,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final color = attendance.isValidated
        ? AppTheme.successColor
        : attendance.isRejected
            ? AppTheme.errorColor
            : AppTheme.warningColor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                  child: Text(
                    attendance.studentName.isNotEmpty
                        ? attendance.studentName[0].toUpperCase()
                        : 'E',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attendance.studentName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Código: ${attendance.studentCode}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    attendance.status.toUpperCase(),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              attendance.talkTitle,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'Método: ${attendance.method.toUpperCase()} • ${AppDateUtils.formatDateTime(attendance.timestamp)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            if (attendance.method == AppConstants.methodVoucher) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (onPreviewVoucher != null)
                    TextButton.icon(
                      onPressed: onPreviewVoucher,
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('Ver adjunto'),
                    ),
                  const Spacer(),
                  if (attendance.isPending) ...[
                    OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(84, 34),
                        foregroundColor: AppTheme.errorColor,
                        side: const BorderSide(color: AppTheme.errorColor),
                      ),
                      child: const Text('Rechazar'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(84, 34),
                        backgroundColor: AppTheme.successColor,
                      ),
                      child: const Text('Aprobar'),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
