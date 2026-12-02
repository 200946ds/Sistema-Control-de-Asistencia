import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/pages/attendance_report_page.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/pages/generate_qr_page.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/pages/qr_scanner_page.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/providers/auth_provider.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/pages/create_talk_page.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/custom_button.dart';

class TalkDetailPage extends ConsumerStatefulWidget {
  final Talk talk;

  const TalkDetailPage({super.key, required this.talk});

  @override
  ConsumerState<TalkDetailPage> createState() => _TalkDetailPageState();
}

class _TalkDetailPageState extends ConsumerState<TalkDetailPage> {
  late Talk _talk;

  @override
  void initState() {
    super.initState();
    _talk = widget.talk;
  }

  Future<void> _showVoucherUploadSheet() async {
    String? selectedPath;
    String? selectedName;
    final notesCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Subir Comprobante de Contingencia',
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Adjunta una foto o documento PDF que acredite tu participación.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final img = await picker.pickImage(
                              source: ImageSource.gallery,
                            );
                            if (img != null) {
                              setModalState(() {
                                selectedPath = img.path;
                                selectedName = img.name;
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Foto / Galería'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final res = await FilePicker.platform.pickFiles(
                              type: FileType.custom,
                              allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                            );
                            if (res != null && res.files.isNotEmpty) {
                              final file = res.files.first;
                              setModalState(() {
                                selectedPath = file.path ?? file.name;
                                selectedName = file.name;
                              });
                            }
                          },
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Archivo PDF'),
                        ),
                      ),
                    ],
                  ),
                  if (selectedName != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppTheme.successColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedName!,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Observación / Resumen breve (opcional)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    label: 'Enviar Comprobante',
                    icon: Icons.send_rounded,
                    onPressed: selectedPath == null
                        ? null
                        : () async {
                            Navigator.of(ctx).pop();
                            final result = await ref
                                .read(attendanceProvider.notifier)
                                .markByVoucher(
                                  talk: _talk,
                                  voucherPath: selectedPath!,
                                  voucherName: selectedName ?? 'comprobante',
                                  notes: notesCtrl.text.trim(),
                                );
                            if (!mounted) return;
                            if (result != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result.isSynced
                                        ? 'Comprobante enviado para validación del docente'
                                        : 'Modo Offline: comprobante guardado en caché local',
                                  ),
                                  backgroundColor: AppTheme.successColor,
                                ),
                              );
                            } else {
                              final err =
                                  ref.read(attendanceProvider).errorMessage;
                              if (err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(err),
                                    backgroundColor: AppTheme.errorColor,
                                  ),
                                );
                              }
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Charla'),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Editar charla',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final updated = await Navigator.of(context).push<Talk>(
                  MaterialPageRoute(
                    builder: (_) => CreateTalkPage(talkToEdit: _talk),
                  ),
                );
                if (updated != null && mounted) {
                  setState(() => _talk = updated);
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _talk.area,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _talk.titulo,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 14),
                      _InfoRow(
                        icon: Icons.person_outline,
                        label: 'Ponente',
                        value: _talk.ponente,
                      ),
                      _InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Fecha',
                        value: AppDateUtils.formatDate(_talk.fecha),
                      ),
                      _InfoRow(
                        icon: Icons.access_time,
                        label: 'Horario',
                        value:
                            '${AppDateUtils.formatTimeRange(_talk.horaInicio, _talk.horaFin)} (${_talk.duracionHoras} h)',
                      ),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Lugar',
                        value: _talk.lugar,
                      ),
                      if (_talk.descripcion.isNotEmpty) ...[
                        const Divider(height: 24),
                        const Text(
                          'Sumilla',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _talk.descripcion,
                          style: TextStyle(
                            color: Colors.grey[800],
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (isAdmin) ...[
                CustomButton(
                  label: 'Mostrar Código QR / Emisión',
                  icon: Icons.qr_code_2_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GenerateQrPage(talk: _talk),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Ver Asistentes y Comprobantes',
                  icon: Icons.people_outline,
                  isOutlined: true,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AttendanceReportPage(
                          talkId: _talk.id,
                          talkTitle: _talk.titulo,
                        ),
                      ),
                    );
                  },
                ),
              ] else ...[
                CustomButton(
                  label: 'Marcar Asistencia vía QR',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const QrScannerPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Subir Comprobante (Contingencia)',
                  icon: Icons.upload_file_outlined,
                  isOutlined: true,
                  onPressed: _showVoucherUploadSheet,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 10),
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
