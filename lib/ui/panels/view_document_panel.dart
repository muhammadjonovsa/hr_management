import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import '../../data/providers/app_data_provider.dart';
import '../../data/dto/document_dto.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class ViewDocumentPanel extends StatefulWidget {
  final VoidCallback onBack;
  final int employeeId;

  const ViewDocumentPanel({super.key, required this.onBack, required this.employeeId});

  @override
  State<ViewDocumentPanel> createState() => _ViewDocumentPanelState();
}

class _ViewDocumentPanelState extends State<ViewDocumentPanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<AppDataProvider>()
          .loadDocuments(widget.employeeId)
          .catchError((Object _) {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final emp = data.employees.where((e) => e.id == widget.employeeId).firstOrNull;
    final empName = emp?.fullName ?? '';
    final docs = data.backendDocuments;
    final activeDisciplines = data.disciplinaryActions
        .where((d) => d.employeeNameDisplay == empName && d.status == 'active')
        .toList();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): widget.onBack,
      },
      child: Focus(
        autofocus: true,
        child: Panel(
      title: 'Ҳужжатларни кўриш',
      trailing: IconButton(
        icon: Icon(Icons.arrow_back, color: AppDesign.primaryBlue),
        onPressed: widget.onBack,
        tooltip: 'Орқага',
      ),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: Container(
                  width: (constraints.maxWidth * 0.5).clamp(300, 500),
                  decoration: BoxDecoration(
                    color: AppDesign.primaryBlue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppDesign.primaryBlue.withValues(alpha: 0.1)),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      Text(
                        emp?.fullName ?? '?.?.?.',
                        style: TextStyle(
                          color: AppDesign.primaryBlue,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                        Text(
                          activeDisciplines.isNotEmpty
                              ? 'Жазолар: ${activeDisciplines.map((d) => '${d.type} ${d.date}').join(", ")}'
                              : 'Жазолар: Йўқ',
                          style: TextStyle(
                            color: activeDisciplines.isNotEmpty ? Colors.red : AppDesign.successGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Row(
              children: [
                Text('Ҳужжатлар:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppDesign.primaryBlue)),
                const Spacer(),
                CustomButton(
                  text: 'Ҳужжат қўшиш',
                  icon: Icons.add,
                  onPressed: () => _showAddDocDialog(context, widget.employeeId),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: docs.isEmpty
                ? Center(child: Text('Ҳужжатлар мавжуд эмас', style: TextStyle(color: AppDesign.textMuted, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final doc = docs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(Icons.description, color: AppDesign.primaryBlue),
                          title: Text('${documentTypeRu(doc.type)} · ${doc.fileName}'),
                          subtitle: Text('${doc.contentType} · ${_formatFileSize(doc.fileSize)}', style: TextStyle(fontSize: 12, color: AppDesign.textMuted)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
        ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _showAddDocDialog(BuildContext context, int employeeId) {
    final typeCtl = TextEditingController();
    String? selectedType;
    showDesktopDialog(
      context: context,
      title: 'Ҳужжат қўшиш',
      content: Column(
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
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            if (selectedType == null) return;
            final provider = context.read<AppDataProvider>();
            final result = await file_picker.FilePicker.platform.pickFiles(type: file_picker.FileType.any);
            if (result != null && result.files.single.path != null) {
              final navCtx = context;
              try {
                await provider.uploadDocument(
                  employeeId,
                  selectedType!,
                  result.files.single.path!,
                );
                if (navCtx.mounted) {
                  Navigator.pop(navCtx);
                  ScaffoldMessenger.of(navCtx).showSnackBar(
                    SnackBar(content: Text('Ҳужжат муваффақиятли юкланди'), backgroundColor: AppDesign.successGreen),
                  );
                  provider.loadDocuments(employeeId);
                }
              } catch (e) {
                if (navCtx.mounted) {
                  ScaffoldMessenger.of(navCtx).showSnackBar(
                    SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                  );
                }
              }
            }
          },
          child: Text('Ҳужжат қўшиш', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
