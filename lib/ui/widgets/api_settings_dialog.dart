import 'package:flutter/material.dart';
import '../../core/app_config.dart';
import '../core/design_system.dart';

class ApiSettingsDialog extends StatefulWidget {
  const ApiSettingsDialog({super.key});

  @override
  State<ApiSettingsDialog> createState() => _ApiSettingsDialogState();
}

class _ApiSettingsDialogState extends State<ApiSettingsDialog> {
  late final TextEditingController _urlCtl;
  String? _error;
  bool _saving = false;
  bool _testing = false;
  bool? _testOk;
  String? _testResult;

  @override
  void initState() {
    super.initState();
    _urlCtl = TextEditingController(text: AppConfig.baseUrl);
  }

  @override
  void dispose() {
    _urlCtl.dispose();
    super.dispose();
  }

  String? _validate() {
    final raw = _urlCtl.text.trim();
    if (raw.isEmpty) return 'Manzil kiritilmagan';
    final value = AppConfig.ensureScheme(raw);
    final uri = Uri.tryParse(value);
    if (uri == null || uri.host.isEmpty) {
      return 'Manzil noto\'g\'ri — misol: https://10.64.110.57:8081';
    }
    return null;
  }

  Future<void> _testConnection() async {
    final validationError = _validate();
    if (validationError != null) {
      setState(() {
        _error = validationError;
        _testResult = null;
        _testOk = null;
      });
      return;
    }
    setState(() {
      _testing = true;
      _error = null;
      _testResult = null;
      _testOk = null;
    });
    final working = await AppConfig.findReachableBaseUrl(_urlCtl.text);
    if (!mounted) return;
    setState(() {
      _testing = false;
      if (working != null) {
        _testOk = true;
        _testResult = 'Manzil ishlaydi — $working';
      } else {
        _testOk = false;
        _testResult = 'Ulanishmadi — manzilni tekshiring';
      }
    });
  }

  Future<void> _save() async {
    final validationError = _validate();
    if (validationError != null) {
      setState(() {
        _error = validationError;
        _testResult = null;
        _testOk = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    // For scheme-less input pick the scheme that actually works (https first,
    // then http) so a LAN backend on plain HTTP is saved correctly.
    final working = await AppConfig.findReachableBaseUrl(_urlCtl.text);
    final toSave =
        working ?? AppConfig.ensureScheme(_urlCtl.text);
    final ok = await AppConfig.save(toSave);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = 'Faylga yozishda xatolik — dastur papkasi yozish uchun ochiq emas';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final testColor =
        _testOk == true ? AppDesign.successGreen : AppDesign.dangerRed;
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings_outlined, color: AppDesign.primaryBlue),
          const SizedBox(width: 10),
          const Text('Server sozlamalari'),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'API manzili (baseUrl)',
              style: TextStyle(fontSize: 13, color: AppDesign.textMuted),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _urlCtl,
              decoration: InputDecoration(
                hintText: 'https://10.64.110.57:8081',
                prefixIcon: const Icon(Icons.dns_outlined, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 6),
            Text(
              'Namuna: 10.64.110.57:8081 yoki localhost:8081',
              style: TextStyle(fontSize: 11, color: AppDesign.textMuted),
            ),
            const SizedBox(height: 10),
            Text(
              'Joriy: ${AppConfig.baseUrl}',
              style: TextStyle(fontSize: 12, color: AppDesign.textMuted),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _testing || _saving ? null : _testConnection,
              icon: _testing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.network_check,
                      color: AppDesign.primaryBlue, size: 20),
              label: Text(
                _testing ? 'Tekshirilmoqda...' : 'Test ulanish',
                style: TextStyle(color: AppDesign.primaryBlue),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppDesign.primaryBlue),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
            if (_testResult != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    _testOk == true
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 18,
                    color: testColor,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _testResult!,
                      style: TextStyle(color: testColor, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: TextStyle(color: AppDesign.dangerRed, fontSize: 13)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving || _testing
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Bekor qilish'),
        ),
        ElevatedButton(
          onPressed: _saving || _testing ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppDesign.primaryBlue,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Text('Saqlash'),
        ),
      ],
    );
  }
}
