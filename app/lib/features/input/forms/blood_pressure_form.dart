import 'package:blood_pressure_app/features/input/forms/form_base.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/blood_pressure/body_position_extension.dart';
import 'package:blood_pressure_app/model/blood_pressure/measurement_location_extension.dart';
import 'package:blood_pressure_app/model/blood_pressure/pressure_unit.dart';
import 'package:blood_pressure_app/model/storage/settings.dart';
import 'package:flutter/services.dart';
import 'package:health_data_store/health_data_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Value produced by [BloodPressureForm].
typedef BloodPressureFormValue = ({
  int? sys,
  int? dia,
  int? pul,
  BodyPosition? bodyPosition,
  MeasurementLocation? measurementLocation,
});

/// Form to enter blood pressure values, body position, and measurement location.
class BloodPressureForm extends FormBase<BloodPressureFormValue> {
  /// Create form to enter blood pressure values and metadata.
  const BloodPressureForm({super.key,
    super.initialValue,
  });

  @override
  BloodPressureFormState createState() => BloodPressureFormState();
}

/// State of form to enter blood pressure values, body position, and measurement location.
class BloodPressureFormState extends FormStateBase<BloodPressureFormValue, BloodPressureForm> {
  final _formKey = GlobalKey<FormState>();

  final _sysFocusNode = FocusNode();
  final _diaFocusNode = FocusNode();
  final _pulFocusNode = FocusNode();
  final _bodyPositionFocusNode = FocusNode(skipTraversal: true);
  final _measurementLocationFocusNode = FocusNode(skipTraversal: true);

  late final TextEditingController _sysController;
  late final TextEditingController _diaController;
  late final TextEditingController _pulController;

  BodyPosition? _bodyPosition;
  MeasurementLocation? _measurementLocation;

  @override
  void initState() {
    super.initState();
    _sysController = TextEditingController(text: widget.initialValue?.sys?.toString() ?? '');
    _diaController = TextEditingController(text: widget.initialValue?.dia?.toString() ?? '');
    _pulController = TextEditingController(text: widget.initialValue?.pul?.toString() ?? '');
    _bodyPosition = widget.initialValue?.bodyPosition;
    _measurementLocation = widget.initialValue?.measurementLocation;
    _sysFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _sysFocusNode.dispose();
    _diaFocusNode.dispose();
    _pulFocusNode.dispose();
    _bodyPositionFocusNode.dispose();
    _measurementLocationFocusNode.dispose();
    _sysController.dispose();
    _diaController.dispose();
    _pulController.dispose();
    super.dispose();
  }

  @override
  bool validate() {
    if (_sysController.text.isEmpty
        && _diaController.text.isEmpty
        && _pulController.text.isEmpty) {
      return true;
    }
    return _formKey.currentState?.validate() ?? false;
  }

  @override
  BloodPressureFormValue? save() {
    if (!validate()
      || (int.tryParse(_sysController.text) == null
      && int.tryParse(_diaController.text) == null
      && int.tryParse(_pulController.text) == null)) {
      return null;
    }
    return (
      sys: int.tryParse(_sysController.text),
      dia: int.tryParse(_diaController.text),
      pul: int.tryParse(_pulController.text),
      bodyPosition: _bodyPosition,
      measurementLocation: _measurementLocation,
    );
  }

  @override
  bool isEmptyInputFocused() => (_diaFocusNode.hasFocus && _diaController.text.isEmpty)
   || (_pulFocusNode.hasFocus && _pulController.text.isEmpty);

  @override
  void fillForm(BloodPressureFormValue? value) => setState(() {
    if (value == null) {
      _sysController.text = '';
      _diaController.text = '';
      _pulController.text = '';
      _bodyPosition = null;
      _measurementLocation = null;
    } else {
      if (value.dia != null) _diaController.text = value.dia.toString();
      if (value.pul != null) _pulController.text = value.pul.toString();
      if (value.sys != null) _sysController.text = value.sys.toString();
      if (value.bodyPosition != null) _bodyPosition = value.bodyPosition;
      if (value.measurementLocation != null) _measurementLocation = value.measurementLocation;
    }
  });

  @override
  bool get isEmpty => (
      _sysController.text.isEmpty
      && _diaController.text.isEmpty
      && _pulController.text.isEmpty
      && _bodyPosition == null
      && _measurementLocation == null
  );

  Widget _buildValueInput({
    String? labelText,
    FocusNode? focusNode,
    TextEditingController? controller,
    String? Function(String?)? validator,
    required double lowerLimit,
    required double upperLimit,
  }) => Expanded(
    child: TextFormField(
      focusNode: focusNode,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (String value) {
        if (value.isNotEmpty
            && (int.tryParse(value) ?? -1) > 40) {
          FocusScope.of(context).nextFocus();
        }
      },
      validator: (String? value) {
        final settings = context.read<Settings>();
        if (!settings.allowMissingValues
            && (value == null
                || value.isEmpty
                || int.tryParse(value) == null)) {
          return AppLocalizations.of(context)!.errNaN;
        } else if (settings.validateInputs
            && (int.tryParse(value ?? '') ?? -1) <= lowerLimit) {
          return AppLocalizations.of(context)!.errUnrealistic;
        } else if (settings.validateInputs
            && (int.tryParse(value ?? '') ?? 0) >= upperLimit) {
          return AppLocalizations.of(context)!.errUnrealistic;
        }
        return validator?.call(value);
      },
      decoration: InputDecoration(
        labelText: labelText,
      ),
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );

  Widget _buildDropdown<T>({
    required String labelText,
    required FocusNode focusNode,
    required T? value,
    required List<DropdownMenuItem<T?>> items,
    required ValueChanged<T?> onChanged,
  }) => InputDecorator(
    decoration: InputDecoration(
      labelText: labelText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T?>(
        focusNode: focusNode,
        value: value,
        isExpanded: true,
        items: items,
        onChanged: onChanged,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildValueInput(
                focusNode: _sysFocusNode,
                controller: _sysController,
                labelText: localizations.sysLong,
                lowerLimit: Pressure.mmHg(80).inUnit(context.watch<Settings>().preferredPressureUnit),
                upperLimit: Pressure.mmHg(200).inUnit(context.watch<Settings>().preferredPressureUnit),
              ),
              const SizedBox(width: 8,),
              _buildValueInput(
                labelText: localizations.diaLong,
                controller: _diaController,
                focusNode: _diaFocusNode,
                lowerLimit: Pressure.mmHg(40).inUnit(context.watch<Settings>().preferredPressureUnit),
                upperLimit: Pressure.mmHg(150).inUnit(context.watch<Settings>().preferredPressureUnit),
                validator: (value) {
                  if (context.read<Settings>().validateInputs
                    && (int.tryParse(value ?? '') ?? 0)
                      >= (int.tryParse(_sysController.text) ?? 1)) {
                    return AppLocalizations.of(context)?.errDiaGtSys;
                  }
                  return null;
                },
              ),
              const SizedBox(width: 8,),
              _buildValueInput(
                controller: _pulController,
                focusNode: _pulFocusNode,
                labelText: localizations.pulLong,
                lowerLimit: 50,
                upperLimit: 250,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDropdown<BodyPosition>(
            labelText: localizations.bodyPosition,
            focusNode: _bodyPositionFocusNode,
            value: _bodyPosition,
            items: [
              DropdownMenuItem<BodyPosition?>(
                value: null,
                child: Text(localizations.notSet),
              ),
              for (final pos in BodyPosition.values)
                DropdownMenuItem<BodyPosition?>(
                  value: pos,
                  child: Text(pos.localize(localizations)),
                ),
            ],
            onChanged: (value) => setState(() => _bodyPosition = value),
          ),
          const SizedBox(height: 12),
          _buildDropdown<MeasurementLocation>(
            labelText: localizations.measurementLocation,
            focusNode: _measurementLocationFocusNode,
            value: _measurementLocation,
            items: [
              DropdownMenuItem<MeasurementLocation?>(
                value: null,
                child: Text(localizations.notSet),
              ),
              for (final loc in MeasurementLocation.values)
                DropdownMenuItem<MeasurementLocation?>(
                  value: loc,
                  child: Text(loc.localize(localizations)),
                ),
            ],
            onChanged: (value) => setState(() => _measurementLocation = value),
          ),
        ],
      ),
    );
  }
}
