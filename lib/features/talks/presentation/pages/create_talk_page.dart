import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/talks/domain/entities/talk.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/providers/talks_provider.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/custom_button.dart';
import 'package:uuid/uuid.dart';

class CreateTalkPage extends ConsumerStatefulWidget {
  final Talk? talkToEdit;

  const CreateTalkPage({super.key, this.talkToEdit});

  @override
  ConsumerState<CreateTalkPage> createState() => _CreateTalkPageState();
}

class _CreateTalkPageState extends ConsumerState<CreateTalkPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloCtrl;
  late final TextEditingController _ponenteCtrl;
  late final TextEditingController _fechaCtrl;
  late final TextEditingController _horaInicioCtrl;
  late final TextEditingController _horaFinCtrl;
  late final TextEditingController _lugarCtrl;
  late final TextEditingController _duracionCtrl;
  late final TextEditingController _descripcionCtrl;

  late String _selectedArea;
  late String _selectedEstado;

  bool get _isEdit => widget.talkToEdit != null;

  @override
  void initState() {
    super.initState();
    final t = widget.talkToEdit;
    _tituloCtrl = TextEditingController(text: t?.titulo ?? '');
    _ponenteCtrl = TextEditingController(text: t?.ponente ?? '');
    _fechaCtrl = TextEditingController(
      text: t?.fecha ?? AppDateUtils.todayIsoDate(),
    );
    _horaInicioCtrl = TextEditingController(text: t?.horaInicio ?? '09:00');
    _horaFinCtrl = TextEditingController(text: t?.horaFin ?? '11:00');
    _lugarCtrl = TextEditingController(
      text: t?.lugar ?? 'Auditorio de Ingeniería Informática',
    );
    _duracionCtrl = TextEditingController(
      text: t?.duracionHoras.toString() ?? '2.0',
    );
    _descripcionCtrl = TextEditingController(text: t?.descripcion ?? '');

    final availableAreas =
        AppConstants.talkAreas.where((a) => a != 'Todas').toList();
    _selectedArea = (t != null && availableAreas.contains(t.area))
        ? t.area
        : availableAreas.first;
    _selectedEstado = t?.estado ?? 'programada';
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _ponenteCtrl.dispose();
    _fechaCtrl.dispose();
    _horaInicioCtrl.dispose();
    _horaFinCtrl.dispose();
    _lugarCtrl.dispose();
    _duracionCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_fechaCtrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      _fechaCtrl.text = picked.toIso8601String().split('T').first;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final uuid = const Uuid();
    final talk = Talk(
      id: widget.talkToEdit?.id ??
          'CH-${uuid.v4().substring(0, 5).toUpperCase()}',
      titulo: _tituloCtrl.text.trim(),
      ponente: _ponenteCtrl.text.trim(),
      area: _selectedArea,
      fecha: _fechaCtrl.text.trim(),
      horaInicio: _horaInicioCtrl.text.trim(),
      horaFin: _horaFinCtrl.text.trim(),
      lugar: _lugarCtrl.text.trim(),
      duracionHoras: double.tryParse(_duracionCtrl.text.trim()) ?? 1.5,
      descripcion: _descripcionCtrl.text.trim(),
      estado: _selectedEstado,
      qrToken: widget.talkToEdit?.qrToken ??
          uuid.v4().substring(0, 8).toUpperCase(),
      bluetoothActive: widget.talkToEdit?.bluetoothActive ?? false,
    );

    final ok = await ref
        .read(talksProvider.notifier)
        .saveTalk(talk, isEdit: _isEdit);

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Charla actualizada correctamente'
                : 'Charla creada correctamente',
          ),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.of(context).pop(talk);
    } else {
      final err = ref.read(talksProvider).errorMessage;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: AppTheme.errorColor),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(talksProvider).isLoading;
    final areas = AppConstants.talkAreas.where((a) => a != 'Todas').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modificar Charla' : 'Nueva Charla'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _tituloCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Título de la charla *',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingrese el título'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _ponenteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Ponente / Docente *',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingrese el ponente'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedArea,
                      decoration: const InputDecoration(
                        labelText: 'Área temática',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: areas
                          .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedArea = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _fechaCtrl,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Fecha (YYYY-MM-DD)',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _horaInicioCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Hora inicio',
                              hintText: '09:00',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _horaFinCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Hora fin',
                              hintText: '11:00',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _lugarCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Lugar / Auditorio *',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Requerido'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _duracionCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Horas',
                            ),
                            validator: (v) {
                              final val = double.tryParse(v ?? '');
                              if (val == null || val <= 0) return 'Inválido';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedEstado,
                      decoration: const InputDecoration(
                        labelText: 'Estado',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'programada',
                          child: Text('Programada'),
                        ),
                        DropdownMenuItem(
                          value: 'en_curso',
                          child: Text('En curso'),
                        ),
                        DropdownMenuItem(
                          value: 'finalizada',
                          child: Text('Finalizada'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedEstado = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descripcionCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Descripción / Sumilla',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(
                      label: _isEdit ? 'Guardar Cambios' : 'Crear Charla',
                      icon: Icons.save_outlined,
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
