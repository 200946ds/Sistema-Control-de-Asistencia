import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/features/attendance/presentation/providers/attendance_provider.dart';

class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key});

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleQrCode(String rawValue) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final attendance =
        await ref.read(attendanceProvider.notifier).markByQr(rawValue);

    if (!mounted) return;
    if (attendance != null) {
      final syncText = attendance.isSynced
          ? 'Asistencia registrada y sincronizada.'
          : 'Modo Offline: asistencia guardada localmente para sincronizar luego.';

      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: AppTheme.successColor,
            size: 48,
          ),
          title: const Text('¡Asistencia Registrada!'),
          content: Text(
            '${attendance.talkTitle}\n\n$syncText',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop(true);
              },
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    } else {
      final error = ref.read(attendanceProvider).errorMessage ??
          'No se pudo validar el código QR';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _showManualCodeDialog() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ingreso Manual de Código QR'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Código QR de la charla',
            hintText: 'UNSAAC_ASISTENCIA|CH-001|...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Validar'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (code != null && code.trim().isNotEmpty) {
      await _handleQrCode(code.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear QR de Asistencia'),
        actions: [
          IconButton(
            tooltip: 'Linterna',
            icon: const Icon(Icons.flash_on_outlined),
            onPressed: () => _scannerController.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Ingresar código manualmente',
            icon: const Icon(Icons.keyboard_alt_outlined),
            onPressed: _showManualCodeDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isEmpty) return;
              final raw = barcodes.first.rawValue;
              if (raw != null && raw.isNotEmpty) {
                _handleQrCode(raw);
              }
            },
            errorBuilder: (context, error, child) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.videocam_off_outlined,
                        size: 56,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Cámara no disponible en este dispositivo/emulador',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _showManualCodeDialog,
                        icon: const Icon(Icons.keyboard_alt_outlined),
                        label: const Text('Ingresar código QR manualmente'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              color: Colors.black.withValues(alpha: 0.65),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Apunta la cámara al código QR mostrado por el docente/ponente',
                    style: TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _showManualCodeDialog,
                    icon: const Icon(Icons.edit_note, color: Colors.white),
                    label: const Text(
                      '¿Problemas con la cámara? Ingresar código manual',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
