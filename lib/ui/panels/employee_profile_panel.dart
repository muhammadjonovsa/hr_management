import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../data/models/employee.dart';
import '../../data/models/award.dart';
import '../../data/models/disciplinary_action.dart';
import '../../data/models/medical_record.dart';
import '../../data/models/vacation.dart';
import '../../data/dto/document_dto.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class EmployeeProfilePanel extends StatefulWidget {
  final int employeeId;
  final VoidCallback onBack;
  final VoidCallback? onEdit;
  final VoidCallback? onVacation;
  final VoidCallback? onAwards;
  final VoidCallback? onDisciplinary;
  final VoidCallback? onMedicalHistory;

  const EmployeeProfilePanel({
    super.key,
    required this.employeeId,
    required this.onBack,
    this.onEdit,
    this.onVacation,
    this.onAwards,
    this.onDisciplinary,
    this.onMedicalHistory,
  });

  @override
  State<EmployeeProfilePanel> createState() => _EmployeeProfilePanelState();
}

class _EmployeeProfilePanelState extends State<EmployeeProfilePanel> {
  String _docSearch = '';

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

  String _statusLabel(String status) {
    switch (status) {
      case 'active': return 'Фаол';
      case 'vacation': return 'Таътилда';
      case 'sick_leave': return 'Касалда';
      case 'pensioner': return 'Нафақада';
      default: return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active': return AppDesign.successGreen;
      case 'vacation': return const Color(0xFFECA322);
      case 'sick_leave': return AppDesign.dangerRed;
      case 'pensioner': return AppDesign.textMuted;
      default: return AppDesign.textMuted;
    }
  }

  void _addDocument(int employeeId) {
    final typeCtl = TextEditingController();
    final descCtl = TextEditingController();
    String? selectedFilePath;
    String? selectedFileName;
    String? selectedType;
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
            DesktopTextField(label: 'Изоҳ', hint: 'Изоҳ', controller: descCtl),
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
            if (selectedType == null) return;
            final navCtx = context;
            if (selectedFilePath != null) {
              try {
                await navCtx.read<AppDataProvider>().uploadDocument(
                  employeeId,
                  selectedType!,
                  selectedFilePath!,
                );
              } catch (e) {
                if (navCtx.mounted) {
                  ScaffoldMessenger.of(navCtx).showSnackBar(
                    SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                  );
                }
                return;
              }
            }
            if (navCtx.mounted) {
              Navigator.pop(navCtx);
              navCtx.read<AppDataProvider>().loadDocuments(employeeId);
            }
          },
          child: Text('Сақлаш', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  void _openDocUrl(DocumentResponse doc) {
    if (doc.fileUrl.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Файл: ${doc.fileName} (${doc.fileUrl})'), backgroundColor: AppDesign.primaryBlue),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final emp = data.employees.where((e) => e.id == widget.employeeId).firstOrNull;
    if (emp == null) {
      return Panel(
        title: 'Ходим профили',
        trailing: CustomButton(text: 'Орқага', icon: Icons.arrow_back, onPressed: widget.onBack),
        child: Center(child: Text('Ходим топилмади', style: TextStyle(color: AppDesign.textMuted, fontSize: 16))),
      );
    }

    final deptName = emp.departmentNameStr;
    final posName = emp.staffPositionNameStr;
    final empName = emp.fullName;
    final awards = data.awards.where((a) => a.employeeNameDisplay == empName).toList();
    final disciplines = data.disciplinaryActions.where((d) => d.employeeNameDisplay == empName && d.status == 'active').toList();
    final medRecords = data.medicalRecords.where((m) => m.employeeNameDisplay == empName).toList();
    final vacations = data.vacations.where((v) => v.employeeNameDisplay == empName).toList();
    final documents = data.backendDocuments;

    final filteredDocs = _docSearch.isEmpty
        ? documents
        : documents.where((d) =>
            d.type.toLowerCase().contains(_docSearch.toLowerCase()) ||
            d.fileName.toLowerCase().contains(_docSearch.toLowerCase())).toList();

    return Panel(
      title: 'Ходим профили',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(text: 'Орқага', icon: Icons.arrow_back, onPressed: widget.onBack),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(emp, deptName, posName),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _buildLeftSections(emp, deptName, posName, awards, disciplines, medRecords, vacations)),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: _buildRightSection(filteredDocs, documents.length, emp.id ?? 0)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Employee emp, String deptName, String posName) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppDesign.primaryBlue.withValues(alpha: 0.15)),
        color: AppDesign.tableHeaderBg,
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppDesign.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: emp.photoPath != null && emp.photoPath!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(emp.photoPath!, fit: BoxFit.cover, errorBuilder: (_, _, _) => Icon(Icons.person, size: 36, color: AppDesign.primaryBlue)),
                  )
                : Icon(Icons.person, size: 36, color: AppDesign.primaryBlue),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(emp.fullName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppDesign.textDark)),
                const SizedBox(height: 4),
                Text('$posName · $deptName', style: TextStyle(fontSize: 14, color: AppDesign.textMuted)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _statusBadge(emp.status),
                    const SizedBox(width: 12),
                    Text('ID: ${emp.id}', style: TextStyle(fontSize: 13, color: AppDesign.textMuted)),
                    const SizedBox(width: 16),
                    Text('Қабул қилинган: ${emp.hireDate}', style: TextStyle(fontSize: 13, color: AppDesign.textMuted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor(status)),
      ),
    );
  }

  Widget _buildLeftSections(Employee emp, String deptName, String posName,
      List<Award> awards, List<DisciplinaryAction> disciplines,
      List<MedicalRecord> medRecords, List<Vacation> vacations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionCard('Асосий маълумотлар', [
          _infoRow('ФИО', emp.fullName),
          _infoRow('Унвон', emp.rank.isNotEmpty ? emp.rank : 'Кўрсатилмаган'),
          _infoRow('Бўлим', deptName.isNotEmpty ? deptName : 'Кўрсатилмаган'),
          _infoRow('Лавозим', posName.isNotEmpty ? posName : 'Кўрсатилмаган'),
          _infoRow('Ҳолат', _statusLabel(emp.status)),
          _infoRow('Ишга қабул', emp.hireDate.isNotEmpty ? emp.hireDate : 'Кўрсатилмаган'),
        ]),
        const SizedBox(height: 16),
        _sectionCard('Асосий маълумотлар', [
          _infoRow('Туғилган сана', emp.birthDate.isNotEmpty ? emp.birthDate : 'Кўрсатилмаган'),
          _infoRow('Тел рақам', emp.phone.isNotEmpty ? emp.phone : 'Кўрсатилмаган'),
          _infoRow('Email', emp.email.isNotEmpty ? emp.email : 'Кўрсатилмаган'),
          _infoRow('Манзил', emp.address.isNotEmpty ? emp.address : 'Кўрсатилмаган'),
        ]),
        _sectionCard('Таътил тарихи', [
          if (vacations.isEmpty)
            _infoRow('Маълумот йўқ', '')
          else
            ...vacations.map((v) => _infoRow(
              '${v.type} (${v.status})',
              '${v.startDate} - ${v.endDate}',
            )),
          if (widget.onVacation != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('Таътиллар бошқаруви', style: TextStyle(fontSize: 12)),
                onPressed: () => widget.onVacation?.call(),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        _sectionCard('Мукофотлар', [
          if (awards.isEmpty)
            _infoRow('Маълумот йўқ', '')
          else
            ...awards.map((a) => _infoRow(a.type, a.date)),
          if (widget.onAwards != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('Мукофотлар бошқаруви', style: TextStyle(fontSize: 12)),
                onPressed: () => widget.onAwards?.call(),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        _sectionCard('Интезомий жазолар', [
          if (disciplines.isEmpty)
            _infoRow('Маълумот йўқ', '')
          else
            ...disciplines.map((d) => _infoRow(d.type, d.date)),
          if (widget.onDisciplinary != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('Интезомий жазолар бошқаруви', style: TextStyle(fontSize: 12)),
                onPressed: () => widget.onDisciplinary?.call(),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        _sectionCard('Касаллик тарихи', [
          if (medRecords.isEmpty)
            _infoRow('Маълумот йўқ', '')
          else
            ...medRecords.map((m) => _infoRow(m.diagnosis, '${m.startDate} - ${m.endDate}')),
          if (widget.onMedicalHistory != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('Касаллик тарихи бошқаруви', style: TextStyle(fontSize: 12)),
                onPressed: () => widget.onMedicalHistory?.call(),
              ),
            ),
          ],
        ]),
      ],
    );
  }

  Widget _sectionCard(String title, List<Widget> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesign.borderColor.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppDesign.textDark)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: TextStyle(fontSize: 13, color: AppDesign.textMuted))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppDesign.textDark))),
        ],
      ),
    );
  }

  Widget _buildRightSection(List<DocumentResponse> filteredDocs, int totalDocs, int employeeId) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesign.borderColor.withValues(alpha: 0.5)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Ҳужжатлар ($totalDocs)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppDesign.textDark)),
              CustomButton(text: 'Қўшиш', icon: Icons.add, onPressed: () => _addDocument(employeeId)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ҳужжат қидириш...',
              prefixIcon: const Icon(Icons.search, size: 18),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              filled: true,
              fillColor: AppDesign.backgroundLight,
            ),
            onChanged: (v) => setState(() => _docSearch = v),
          ),
          const SizedBox(height: 12),
          if (filteredDocs.isEmpty)
            Padding(padding: EdgeInsets.all(20), child: Center(
              child: Text('Ҳужжатлар мавжуд эмас', style: TextStyle(color: AppDesign.textMuted)),
            ))
          else
            ...filteredDocs.map((doc) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppDesign.borderColor.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                dense: true,
                leading: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppDesign.primaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.description, size: 18, color: AppDesign.primaryBlue),
                ),
                title: Text('${documentTypeRu(doc.type)} · ${doc.fileName}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text('${doc.contentType} · ${_formatFileSize(doc.fileSize)}', style: TextStyle(fontSize: 11, color: AppDesign.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (doc.fileUrl.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.open_in_new, size: 18, color: AppDesign.primaryBlue),
                        tooltip: 'Файлни очиш',
                        onPressed: () => _openDocUrl(doc),
                      ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }
}
