import 'package:blood_pressure_app/components/input_dialog.dart';
import 'package:blood_pressure_app/features/data_picker/filter_button.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/storage/interval_store_manager.dart';
import 'package:blood_pressure_app/model/storage/types/interval_storage_setting.dart';
import 'package:blood_pressure_app/model/storage/types/time_step.dart';
import 'package:health_data_store/health_data_store.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:week_of_year/date_week_extensions.dart';

/// A selector for [IntervalStorage] values.
///
/// Allows selection [IntervalStorage.currentRange] and moving intervall wise
/// in both directions.
class IntervalPicker extends StatelessWidget {
  /// Create a selector for [IntervalStorage] values.
  const IntervalPicker({super.key,
    required this.type,
    this.customRangePickerCurrentDay,
  });

  /// Which range to display and modify.
  final IntervalStoreManagerLocation type;

  /// The day from which to start the custom date range picker.
  ///
  /// Defaults to the current day which is the desired value in all non-test scenarios.
  final DateTime? customRangePickerCurrentDay;
  
  @override
  Widget build(BuildContext context) => Consumer<IntervalStoreManager>(
    builder: (context, intervallStoreManager, _) {
      final interval = intervallStoreManager.get(type);
      final loc = AppLocalizations.of(context)!;
      final start = interval.currentRange.start;
      final end = interval.currentRange.end;
      final String intervallDisplayText = switch (interval.stepSize) {
        TimeStep.day => DateFormat.yMMMd().format(start),
        TimeStep.week => loc.weekOfYear(start.weekOfYear, start.year),
        TimeStep.month => DateFormat.yMMM().format(interval.currentRange.start),
        TimeStep.year => DateFormat.y().format(interval.currentRange.start),
        TimeStep.lifetime => '-',
        TimeStep.last7Days || TimeStep.last30Days || TimeStep.custom  || TimeStep.lastNDays =>
          '${DateFormat.yMMMd().format(start)} - ${DateFormat.yMMMd().format(end)}',
      };
      return Column(
        children: [
          Text(intervallDisplayText, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Row(
            children: [
              MaterialButton(
                onPressed: () => interval.moveDataRangeByStep(-1),
                child: const Icon(Icons.chevron_left, size: 48),
              ),
              Expanded(
                child: DropdownButton<TimeStep>(
                  value: interval.stepSize,
                  isExpanded: true,
                  onChanged: (TimeStep? value) async {
                    if (value == TimeStep.custom) {
                      final res = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime.fromMillisecondsSinceEpoch(1),
                        lastDate: customRangePickerCurrentDay ?? DateTime.now(),
                        currentDate: customRangePickerCurrentDay,
                      );
                      if (res != null) {
                        interval.changeStepSize(value!);
                        interval.customRange = DateRange(
                          start: res.start.copyWith(hour: 0, minute: 0, second: 0),
                          end: res.end.copyWith(hour: 23, minute: 59, second: 59),
                        );
                      }
                    } if (value == TimeStep.lastNDays && context.mounted) {
                      final res = await showNumberInputDialog(context,
                        hintText: 'n',
                      );
                      if (res != null) {
                        interval.changeStepSize(value!);
                        final now = DateTime.now();
                        interval.customRange = DateRange(
                          start: now.subtract(Duration(days: 1) * res)
                                    .copyWith(hour: 0, minute: 0, second: 0),
                          end: now.copyWith(hour: 23, minute: 59, second: 59),
                        );
                      }
                    } else if (value != null) {
                      interval.changeStepSize(value);
                    }
                  },
                  items: [
                    for (final TimeStep e in TimeStep.values)
                      DropdownMenuItem(value: e,
                          child: Text(e.localize(loc,
                              interval.stepSize == TimeStep.lastNDays
                                  ? interval.currentRange.duration.inDays - 1
                                  : null ))),
                  ]
                ),
              ),
              FilterButton(interval: interval),
              MaterialButton(
                onPressed: () => interval.moveDataRangeByStep(1),
                child: const Icon(Icons.chevron_right, size: 48),
              ),
            ],
          ),
        ],
      );
    },
  );
}
