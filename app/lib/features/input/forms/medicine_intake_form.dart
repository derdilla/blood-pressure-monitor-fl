import 'package:blood_pressure_app/features/input/forms/form_base.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/med_cache.dart';
import 'package:flutter/services.dart';
import 'package:health_data_store/health_data_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Form to enter medicine intakes.
class MedicineIntakeForm extends FormBase<(Medicine, Weight)> {
  /// Create form to enter medicine intakes.
  const MedicineIntakeForm({super.key,
    super.initialValue,
  });

  @override
  FormStateBase<(Medicine, Weight), MedicineIntakeForm> createState() =>
    MedicineIntakeFormState();
}

/// State of form to enter medicine intakes.
class MedicineIntakeFormState extends FormStateBase<(Medicine, Weight), MedicineIntakeForm> {
  final _controller = TextEditingController();

  Medicine? _leadingMed;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.text = _leadingMed?.dosis?.mg.toString() ?? '';

    if (widget.initialValue != null) {
      _leadingMed = widget.initialValue!.$1;
      _controller.text = widget.initialValue!.$2.mg.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  bool validate() {
    if (_leadingMed != null && double.tryParse(_controller.text) == null) {
      setState(() => _error = AppLocalizations.of(context)!.errNaN);
      return false;
    }
    setState(() => _error = null);
    return true;
  }

  @override
  (Medicine, Weight)? save() {
    if (_leadingMed == null || !validate()) return null;
    return (_leadingMed!, Weight.mg(double.parse(_controller.text)));
  }

  @override
  bool isEmptyInputFocused() => false;

  @override
  void fillForm((Medicine, Weight)? value) => setState(() {
    if (value == null) {
      _leadingMed = null;
      _controller.text = '';
    } else {
      _leadingMed = value.$1;
      _controller.text = value.$2.mg.toString();
    }
  });

  @override
  bool get isEmpty => _leadingMed == null;

  @override
  Widget build(BuildContext context) {
    if (_leadingMed != null) {
      return TextField(
        decoration: InputDecoration(
          helperText: _leadingMed!.designation,
          labelText: AppLocalizations.of(context)!.dosis,
          prefixIcon: Icon(Icons.medication,
            color: _leadingMed!.color == null ? null : Color(_leadingMed!.color!)),
          suffixIcon: IconButton(
            onPressed: () => setState(() => _leadingMed = null),
            icon: Icon(Icons.close),
          ),
          errorText: _error,
        ),
        controller: _controller,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9,.]'))],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      );
    }
    final meds = context.watch<MedCache>().medications;
    return Column(
      children: [
        for (final m in meds)
          ListTile(
            leading: Icon(Icons.medication, color: m.color == null ? null : Color(m.color!)),
            title: Text(m.designation),
            subtitle: (meds.length == 1)
                ? Text(AppLocalizations.of(context)!.tapToSelect)
                : null,
            onTap: () => setState(() {
              _leadingMed = m;
              _controller.text = _leadingMed?.dosis?.mg.toString() ?? '';
            }),
          ),
      ],
    );
  }
}
