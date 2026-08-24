import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dto/document_dto.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/desktop_dialog.dart';

class DocumentsPanel extends StatefulWidget {
  final ValueChanged<int> onViewDocument;

  const DocumentsPanel({super.key, required this.onViewDocument});

  @override
  State<DocumentsPanel> createState() => _DocumentsPanelState();
}

class _DocumentsPanelState extends State<DocumentsPanel> {
  void _showAddDialog(int employeeId) {
    final typeCtl = TextEditingController();
    String? selectedType;
    String? selectedFilePath;
    String? selectedFileName;
    showDesktopDialog(
      context: context,
      title: 'Ҳужжат қўшиш',
      content: StatefulBuilder(
        builder: (ctx, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DesktopPickerField<String>(
              label: 'Ҳужжат тури',
              hint: 'Ҳужжат турини танланг',
              controller: typeCtl,
              items: documentTypes
                  .map((t) => DesktopPickerItem(label: documentTypeRu(t), value: t))
                  .toList(),
              onSelected: (value) => selectedType = value,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(selectedFileName ?? 'Файл танланмаган', style: TextStyle(fontSize: 13, color: selectedFileName != null ? AppDesign.textDark : AppDesign.textMuted))),
                const SizedBox(width: 8),
                TextButton.icon(
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: const Text('Файл танлаш'),
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(type: FileType.any);
                    if (result != null && result.files.single.path != null) {
                      selectedFilePath = result.files.single.path;
                      selectedFileName = result.files.single.name;
                      setDialogState(() {});
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
          TextButton(
            onPressed: () async {
               if (selectedType == null || selectedFilePath == null) return;
               final navCtx = context;
               try {
                 await navCtx.read<AppDataProvider>().uploadDocument(
                   employeeId,
                   selectedType!,
                   selectedFilePath!,
                 );
                 if (navCtx.mounted) {
                   Navigator.pop(navCtx);
                   ScaffoldMessenger.of(navCtx).showSnackBar(
                     SnackBar(content: Text('Ҳужжат муваффақиятли юкланди'), backgroundColor: AppDesign.successGreen),
                   );
                   navCtx.read<AppDataProvider>().loadDocuments(employeeId);
                 }
               } catch (e) {
                 if (navCtx.mounted) {
                   ScaffoldMessenger.of(navCtx).showSnackBar(
                     SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                   );
                 }
               }
            },
          child: Text('Сақлаш', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final employees = data.employees.where((e) => e.status == 'active').toList();

    return Panel(
      title: 'Ходимлар ҳужжатлари',
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(0.8), 3: FlexColumnWidth(1.2)},
          headers: const ['ФИО', 'Ҳужжатларни кўриш', 'Ҳужжат сони', 'Ҳужжат қўшиш'],
          rows: employees.map((e) {
            return [
              DesktopTableCellText(e.fullName),
              TextButton(
                onPressed: e.id != null ? () => widget.onViewDocument(e.id!) : null,
                child: Text('Кўриш', style: TextStyle(color: AppDesign.primaryBlue)),
              ),
              FutureBuilder<int>(
                future: data.countDocuments(e.id!),
                builder: (context, snapshot) {
                  return DesktopTableCellText(snapshot.data?.toString() ?? '—');
                },
              ),
              TextButton(
                onPressed: e.id != null ? () => _showAddDialog(e.id!) : null,
                child: Text('Қўшиш', style: TextStyle(color: AppDesign.primaryBlue)),
              ),
            ];
          }).toList(),
        ),
    );
  }
}
