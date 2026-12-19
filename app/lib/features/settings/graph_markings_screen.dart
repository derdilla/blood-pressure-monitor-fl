import 'package:blood_pressure_app/components/color_picker.dart';
import 'package:blood_pressure_app/components/input_dialog.dart';
import 'package:blood_pressure_app/l10n/app_localizations.dart';
import 'package:blood_pressure_app/model/horizontal_graph_line.dart';
import 'package:blood_pressure_app/model/storage/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class GraphMarkingsScreen extends StatelessWidget {
  const GraphMarkingsScreen({super.key});

  // TODO: consider adding fullscreen dialog for adding markings (like medicine)
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
     // IMPORTANT: When adding more option, like vertical lines, add navigation bar
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
      ),
      body: Center(child: Consumer<Settings>(
        builder: (context, settings, child) {
          final lines = settings.horizontalGraphLines.toList();
          return ListView.builder(
            itemCount: lines.length + 2, // support first and last row
            itemBuilder: (context, i) {
              if(i == 0) { // first row
                return Container(
                  padding: const EdgeInsets.all(10),
                  child: DefaultTextStyle.merge(
                    child: Text(localizations.horizontalLines),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                );
              }
              if (i > lines.length) { // last row
                return ListTile(
                  leading: const Icon(Icons.add),
                  title: Text(localizations.addLine),
                  onTap: () async {
                    final color = await showColorPickerDialog(context);
                    if (!context.mounted) return;
                    final height = await showNumberInputDialog(context, hintText: localizations.linePositionY);

                    if (color == null || height == null) return;
                    lines.add(HorizontalGraphLine(color, height.round()));
                    settings.horizontalGraphLines = lines;
                  },
                );
              }
              return ListTile(
                leading: Container(
                  width: 40.0,
                  height: 40.0,
                  decoration: BoxDecoration(
                    color: lines[i-1].color,
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(lines[i-1].height.toString()),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    lines.removeAt(i-1);
                    settings.horizontalGraphLines = lines;
                  },
                ),
              );
            },
          );
        },),
      ),
    );
  }
}
