import 'dart:io';

import 'package:flutter/services.dart';
import 'package:compact_color_picker/compact_color_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaled_app/scaled_app.dart';
import 'package:strontianite/main.dart';
import 'package:strontianite/providers/settings_provider.dart';
import 'package:strontianite/views/power_options.dart';

class SettingsPane extends ConsumerStatefulWidget {
  const SettingsPane({super.key});

  @override
  ConsumerState<SettingsPane> createState() => _SettingsPaneState();
}

class _SettingsPaneState extends ConsumerState<SettingsPane> {
  final _textController = TextEditingController();
  final ValueNotifier<Color> _colorNotifier = ValueNotifier(Color(0xFF00A1BC));

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _textController.text = settings.uiScale.toString();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Material(
          child: ListView(
            children: [
              ListTile(title: const Text('UI scale'), onTap: _showScaleDailog),
              ListTile(
                title: const Text('Theme color'),
                onTap: _showThemeDialog,
              ),
              if (Platform.isLinux)
                ListTile(
                  title: const Text('Power options'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PowerOptions()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _colorNotifier.dispose();
    super.dispose();
  }

  void _changeColor(Color color) {
    _colorNotifier.value = color;
  }

  void _showScaleDailog() {
    showDialog(
      context: context,
      builder: (context) {
        return M3EDialog(
          title: 'UI scale',
          content: Material(
            child: M3ETextField(
              controller: _textController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              trailing: const Text('%'),
              label: 'UI scale',
            ),
          ),
          actions: [
            M3EButton.filled(
              onPressed: () {
                try {
                  final intValue = int.parse(_textController.text);
                  if (intValue <= 0) return;
                  ScaledWidgetsFlutterBinding.instance.scaleFactor = (size) {
                    return size.width / intValue;
                  };
                  ref.read(settingsProvider.notifier).updateUiScale(intValue);
                  Navigator.pop(context);
                } catch (e) {
                  debugPrint(e.toString());
                }
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 8,
                children: [Icon(M3EIcons.check_rounded), Text('OK')],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return M3EDialog(
          title: 'Theme color',
          content: Material(
            child: ValueListenableBuilder(
              valueListenable: _colorNotifier,
              builder: (context, value, child) {
                return SizedBox(
                  width: 300,
                  height: 100,
                  child: ColorPicker(
                    onColorChanged: _changeColor,
                    initialColor: _colorNotifier.value,
                  ),
                );
              },
            ),
          ),
          actions: [
            M3EButton.filled(
              onPressed: () {
                themeColor.value = _colorNotifier.value;
                ref
                    .read(settingsProvider.notifier)
                    .updateThemeColor(_colorNotifier.value.toHex());
                Navigator.pop(context);
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 8,
                children: [Icon(M3EIcons.check_rounded), Text('OK')],
              ),
            ),
          ],
        );
      },
    );
  }
}
