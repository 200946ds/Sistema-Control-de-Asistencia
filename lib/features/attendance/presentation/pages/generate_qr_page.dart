import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/providers/talks_provider.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/custom_button.dart';

class GenerateQrPage extends ConsumerStatefulWidget {
  final Talk talk;

  const GenerateQrPage({super.key, required this.talk});

  @override
  ConsumerState<GenerateQrPage> createState() => _GenerateQrPageState();
}

class _GenerateQrPageState extends ConsumerState<GenerateQrPage> {
  late Talk _talk;

  @override
  void initState() {
    super.initState();
    _talk = widget.talk;
  }

  Future<void> _regenerateQr() async {
    final updated =
        await ref.read(talksProvider.notifier).regenerateQrToken(_talk.id);
    if (updated != null && mounted) {
      setState(() => _talk = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código QR dinámico regenerado'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  Future<void> _toggleBluetooth(bool value) async {
    final updated = await ref
        .read(talksProvider.notifier)
        .toggleBluetoothBroadcast(talkId: _talk.id, active: value);
    if (updated != null && mounted) {
      setState(() => _talk = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Validación de Asistencia (QR)')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            _talk.titulo,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_talk.ponente} • ${AppDateUtils.formatDate(_talk.fecha)}',
                            style: TextStyle(color: Colors.grey[600]),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.primaryColor.withValues(alpha: 0.2),
                                width: 2,
                              ),
                            ),
                            child: QrImageView(
                              data: _talk.qrPayload,
                              version: QrVersions.auto,
                              size: 230,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppTheme.primaryColor,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F4F8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _talk.qrPayload,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.copy, size: 18),
                                  tooltip: 'Copiar código',
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: _talk.qrPayload),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Código QR copiado al portapapeles',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomButton(
                            label: 'Regenerar QR Dinámico',
                            icon: Icons.refresh_rounded,
                            onPressed: _regenerateQr,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: SwitchListTile(
                      secondary: Icon(
                        Icons.bluetooth_searching_rounded,
                        color: _talk.bluetoothActive
                            ? AppTheme.primaryColor
                            : Colors.grey,
                      ),
                      title: const Text('Emisión Bluetooth (Proximidad)'),
                      subtitle: Text(
                        _talk.bluetoothActive
                            ? 'Modo visible activo para recibir solicitudes directas en el auditorio'
                            : 'Activa la visibilidad Bluetooth como respaldo sin cámara',
                      ),
                      value: _talk.bluetoothActive,
                      onChanged: _toggleBluetooth,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
