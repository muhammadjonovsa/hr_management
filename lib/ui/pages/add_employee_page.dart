import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class AddEmployeePage extends StatefulWidget {
  const AddEmployeePage({super.key});

  @override
  State<AddEmployeePage> createState() => _AddEmployeePageState();
}

class _AddEmployeePageState extends State<AddEmployeePage> {
  final _formKey = GlobalKey<FormState>();

  final _fio = TextEditingController();
  final _manzil = TextEditingController();
  final _bolim = TextEditingController();
  final _unvon = TextEditingController();
  final _lavozim = TextEditingController();
  final _tugilganKun = TextEditingController();
  final _ishgaQabul = TextEditingController();
  final _unvonSana = TextEditingController();
  final _keyingiOqish = TextEditingController();

  bool _yoshHodim = false;

  @override
  void dispose() {
    _fio.dispose();
    _manzil.dispose();
    _bolim.dispose();
    _unvon.dispose();
    _lavozim.dispose();
    _tugilganKun.dispose();
    _ishgaQabul.dispose();
    _unvonSana.dispose();
    _keyingiOqish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Panel(
      title: 'Янги ходим қўшиш',
      trailing: FilledButton.icon(
        onPressed: () {
          if (_formKey.currentState?.validate() ?? false) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Сақланди (demo)')),
            );
          }
        },
        icon: const Icon(Icons.save),
        label: const Text('Сақлаш'),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, c) {
                final isNarrow = c.maxWidth < 980;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 16) / 2,
                      label: 'ФИО',
                      controller: _fio,
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 16) / 2,
                      label: 'Манзил',
                      controller: _manzil,
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Бўлим',
                      controller: _bolim,
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Унвон',
                      controller: _unvon,
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Лавозим',
                      controller: _lavozim,
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Туғилган кун',
                      controller: _tugilganKun,
                      hintText: 'DD.MM.YYYY',
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Ишга қабул қилинган сана',
                      controller: _ishgaQabul,
                      hintText: 'DD.MM.YYYY',
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 32) / 3,
                      label: 'Эгаллаб турган унвонга тайинланган санаси',
                      controller: _unvonSana,
                      hintText: 'DD.MM.YYYY',
                      requiredField: true,
                    ),
                    _Field(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 16) / 2,
                      label: 'Кейинги ўқишга бориш санаси',
                      controller: _keyingiOqish,
                      hintText: 'DD.MM.YYYY',
                    ),
                    SizedBox(
                      width: isNarrow ? c.maxWidth : (c.maxWidth - 16) / 2,
                      child: _CheckboxTile(
                        title: 'Ёш ходим',
                        value: _yoshHodim,
                        onChanged: (v) => setState(() => _yoshHodim = v ?? false),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Panel(
              title: 'Эслатмалар (PPTX талабларидан)',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  _Note(
                    text:
                        'Ишга кирган вақтидан ҳозирги санани айириб, неча кун/ой/йил стаж чиқариш керак (hisob-kitob logikasi keyin ulanadi).',
                  ),
                  SizedBox(height: 10),
                  _Note(
                    text:
                        'Мукофотланганлар сони: регистрация вақтидаги сон + кейин қўшилган сонлар (Асосий ойнада ҳам кўрсатиш).',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.width,
    required this.label,
    required this.controller,
    this.hintText,
    this.requiredField = false,
  });

  final double width;
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: controller,
        validator: requiredField
            ? (v) => (v == null || v.trim().isEmpty) ? 'Majburiy' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          isDense: true,
        ),
      ),
    );
  }
}

class _CheckboxTile extends StatelessWidget {
  const _CheckboxTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.12)),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Checkbox(value: value, onChanged: onChanged),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black.withValues(alpha: 0.78),
        ),
      ),
    );
  }
}

