import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_exception.dart';
import '../../core/app_config.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/api_settings_dialog.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;

  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  final _nameCtl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _isRegister = false;

  @override
  void dispose() {
    _emailCtl.dispose();
    _passwordCtl.dispose();
    _nameCtl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<AppDataProvider>();
      if (_isRegister) {
        await provider.register(
          fullName: _nameCtl.text.trim(),
          email: _emailCtl.text.trim(),
          password: _passwordCtl.text,
        );
      } else {
        await provider.login(
          email: _emailCtl.text.trim(),
          password: _passwordCtl.text,
        );
      }
      widget.onLoginSuccess();
    } on ApiException catch (e) {
      setState(() {
        if (e.statusCode == 403 && !_isRegister) {
          _error = 'Email ёки парол нотўғри';
        } else {
          _error = e.detail ?? e.message;
        }
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openApiSettings() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const ApiSettingsDialog(),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Server manzili saqlandi: ${AppConfig.baseUrl}'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.backgroundLight,
      body: Stack(
        children: [
          Center(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppDesign.cardShadow,
            border: Border.all(color: AppDesign.borderColor.withValues(alpha: 0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppDesign.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.shield_outlined, size: 32, color: AppDesign.primaryBlue),
              ),
              const SizedBox(height: 20),
              Text('HR Management System',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppDesign.textDark)),
              const SizedBox(height: 6),
              Text(_isRegister ? 'Рўйхатдан ўтиш' : 'Кириш',
                  style: TextStyle(fontSize: 15, color: AppDesign.textMuted)),
              const SizedBox(height: 32),
              if (_isRegister)
                _buildField(_nameCtl, 'ФИО', Icons.person_outline),
              if (_isRegister)
                const SizedBox(height: 14),
              _buildField(_emailCtl, 'Email', Icons.email_outlined),
              const SizedBox(height: 14),
              _buildField(_passwordCtl, 'Пароль', Icons.lock_outline, obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppDesign.dangerRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_error!, style: TextStyle(color: AppDesign.dangerRed, fontSize: 13)),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppDesign.primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(_isRegister ? 'Рўйхатдан ўтиш' : 'Кириш',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => setState(() {
                  _isRegister = !_isRegister;
                  _error = null;
                }),
                child: Text(
                  _isRegister ? 'Аккаунтингиз борми? Кириш' : 'Аккаунтингиз йўқми? Рўйхатдан ўтиш',
                  style: TextStyle(color: AppDesign.primaryBlue, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              tooltip: 'Server sozlamalari',
              onPressed: _openApiSettings,
              icon: Icon(Icons.settings_outlined,
                  color: AppDesign.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(TextEditingController ctl, String label, IconData icon, {bool obscure = false}) {
    return TextField(
      controller: ctl,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      onSubmitted: (_) => _submit(),
    );
  }
}
