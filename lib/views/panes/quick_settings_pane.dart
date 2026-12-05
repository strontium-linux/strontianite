import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaled_app/scaled_app.dart';
import 'package:strontianite/providers/settings_provider.dart';

class QuickSettingsPane extends ConsumerStatefulWidget {
  const QuickSettingsPane({super.key});

  @override
  ConsumerState<QuickSettingsPane> createState() => _QuickSettingsPaneState();
}

class _QuickSettingsPaneState extends ConsumerState<QuickSettingsPane> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final settings = ref.watch(settingsProvider);
    _textController.text = settings.uiScale.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 16,
        children: [_buildPowerOptions(), _buildScaleSetting()],
      ),
    );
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
        onTapOutside: (event) {
          try {
            ref
                .read(settingsProvider.notifier)
                .updateUiScale(int.parse(_textController.text));
            ScaledWidgetsFlutterBinding.instance.scaleFactor = (size) {
              return size.width / int.parse(_textController.text);
            };
          } catch (e) {
            debugPrint(e.toString());
          } finally {
            FocusManager.instance.primaryFocus?.unfocus();
          }
        },
      ),
    );
  }
}
