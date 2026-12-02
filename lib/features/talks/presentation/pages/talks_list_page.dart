import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sistema_control_de_asistencia/core/constants/app_constants.dart';
import 'package:sistema_control_de_asistencia/core/theme/app_theme.dart';
import 'package:sistema_control_de_asistencia/core/utils/date_utils.dart';
import 'package:sistema_control_de_asistencia/features/auth/presentation/providers/auth_provider.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/pages/create_talk_page.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/pages/talk_detail_page.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/providers/talks_provider.dart';
import 'package:sistema_control_de_asistencia/features/talks/presentation/widgets/talk_card.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/empty_state.dart';
import 'package:sistema_control_de_asistencia/shared/widgets/loading_widget.dart';

class TalksListPage extends ConsumerStatefulWidget {
  const TalksListPage({super.key});

  @override
  ConsumerState<TalksListPage> createState() => _TalksListPageState();
}

class _TalksListPageState extends ConsumerState<TalksListPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateFilter() async {
    final current = ref.read(talksProvider).selectedDate;
    final initial =
        current != null ? (DateTime.tryParse(current) ?? DateTime.now()) : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      await ref
          .read(talksProvider.notifier)
          .setDateFilter(picked.toIso8601String().split('T').first);
    }
  }

  Future<void> _importCsvFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    String? csvContent;
    if (file.path != null) {
      csvContent = await File(file.path!).readAsString();
    } else if (file.bytes != null) {
      csvContent = String.fromCharCodes(file.bytes!);
    }

    if (csvContent == null) return;
    final count =
        await ref.read(talksProvider.notifier).importCsvContent(csvContent);
    if (!mounted) return;
    if (count != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Se importaron $count charlas desde CSV'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      final err = ref.read(talksProvider).errorMessage;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: AppTheme.errorColor),
        );
      }
    }
  }

  Future<void> _reloadAssetCsv() async {
    final count = await ref.read(talksProvider.notifier).reloadCsvFromAsset();
    if (!mounted) return;
    if (count != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Catálogo sincronizado desde assets ($count charlas)'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final talksState = ref.watch(talksProvider);
    final user = ref.watch(authProvider).user;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Buscar por título, ponente o lugar...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    ref
                                        .read(talksProvider.notifier)
                                        .setSearchQuery('');
                                  },
                                  icon: const Icon(Icons.close),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onChanged: (v) =>
                            ref.read(talksProvider.notifier).setSearchQuery(v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Filtrar por fecha',
                      onPressed: _pickDateFilter,
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                    if (isAdmin)
                      PopupMenuButton<String>(
                        tooltip: 'Opciones CSV',
                        icon: const Icon(Icons.upload_file_outlined),
                        onSelected: (value) {
                          if (value == 'asset') _reloadAssetCsv();
                          if (value == 'file') _importCsvFile();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'file',
                            child: ListTile(
                              leading: Icon(Icons.folder_open),
                              title: Text('Importar archivo CSV'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'asset',
                            child: ListTile(
                              leading: Icon(Icons.refresh),
                              title: Text('Recargar CSV institucional'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (talksState.selectedDate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        InputChip(
                          label: Text(
                            'Fecha: ${AppDateUtils.formatDate(talksState.selectedDate!)}',
                          ),
                          onDeleted: () => ref
                              .read(talksProvider.notifier)
                              .setDateFilter(null),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppConstants.talkAreas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final area = AppConstants.talkAreas[index];
                      final selected = talksState.selectedArea == area;
                      return ChoiceChip(
                        label: Text(area),
                        selected: selected,
                        onSelected: (_) => ref
                            .read(talksProvider.notifier)
                            .setAreaFilter(area),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: talksState.isLoading && talksState.talks.isEmpty
                ? const LoadingWidget(message: 'Cargando catálogo de charlas...')
                : talksState.talks.isEmpty
                    ? EmptyState(
                        icon: Icons.event_busy_outlined,
                        title: 'No hay charlas registradas',
                        subtitle:
                            'Ajusta los filtros o carga el catálogo desde el archivo CSV.',
                        action: isAdmin
                            ? ElevatedButton.icon(
                                onPressed: _reloadAssetCsv,
                                icon: const Icon(Icons.download_outlined),
                                label: const Text('Cargar CSV Institucional'),
                              )
                            : null,
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(talksProvider.notifier).fetchTalks(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: talksState.talks.length,
                          itemBuilder: (context, index) {
                            final talk = talksState.talks[index];
                            return TalkCard(
                              talk: talk,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TalkDetailPage(talk: talk),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateTalkPage(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Nueva Charla'),
            )
          : null,
    );
  }
}
