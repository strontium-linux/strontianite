import 'dart:io';

import 'package:flutter/services.dart';
import 'package:compact_color_picker/compact_color_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaled_app/scaled_app.dart';
import 'package:strontianite/main.dart';
import 'package:strontianite/providers/settings_provider.dart';

class QuickSettingsPane extends ConsumerStatefulWidget {
  const QuickSettingsPane({super.key});

  @override
  ConsumerState<QuickSettingsPane> createState() => _QuickSettingsPaneState();
}

class _QuickSettingsPaneState extends ConsumerState<QuickSettingsPane> {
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 16,
          children: [
            _buildPowerOptions(),
            _buildScaleSetting(),
            _buildThemeSelector(),
          ],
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

  Widget _buildPowerOptions() {
    return Platform.isLinux
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 16,
            children: [
              _buildPowerOption(
                label: 'Sleep',
                icon: M3EIcons.do_not_disturb_on_rounded,
                color: Color.fromARGB(255, 0, 188, 212),
                onPressed: () {
                  Process.run('systemctl', ['suspend']);
                },
              ),
              _buildPowerOption(
                label: 'Restart',
                icon: M3EIcons.autorenew_rounded,
                color: Color.fromARGB(255, 255, 152, 0),
                onPressed: () {
                  Process.run('reboot', []);
                },
              ),
              _buildPowerOption(
                label: 'Shut down',
                icon: M3EIcons.power_settings_new_rounded,
                color: Color.fromARGB(255, 244, 67, 54),
                onPressed: () {
                  Process.run('systemctl', ['poweroff']);
                },
              ),
            ],
          )
        : Center(child: Text('No power options'));
  }

  Widget _buildPowerOption({
    required String label,
    required IconData icon,
    required Color color,
    Function? onPressed,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 4,
      children: [
        M3EIconButton(
          decoration: M3EIconButtonDecoration(
            backgroundColor: WidgetStatePropertyAll(color),
            foregroundColor: WidgetStatePropertyAll(
              Color.fromARGB(255, 255, 255, 255),
            ),
          ),
          icon: Icon(icon),
          onPressed: () {
            if (onPressed != null) onPressed();
          },
          tooltip: label,
        ),
      ],
    );
  }

  Widget _buildScaleSetting() {
    return FractionallySizedBox(
      widthFactor: 0.5,
      child: M3ETextField(
        controller: _textController,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        trailing: const Text('%'),
        label: 'UI scale',
        onSubmitted: (value) {
          try {
            final intValue = int.parse(value);
            if (intValue <= 0) return;
            ScaledWidgetsFlutterBinding.instance.scaleFactor = (size) {
              return size.width / intValue;
            };
            ref.read(settingsProvider.notifier).updateUiScale(intValue);
          } catch (e) {
            debugPrint(e.toString());
          }
        },
      ),
    );
  }

  Widget _buildThemeSelector() {
    return M3EButton(
      child: const Text('Choose theme color'),
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) {
            return M3EDialog(
              title: 'Choose theme color',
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
      },
    );
  }
}
