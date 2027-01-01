import 'package:material_ui/material_ui.dart';
import 'package:strontianite/handlers/saka_handler.dart';

class SakaTrigger extends StatefulWidget {
  const SakaTrigger({super.key});

  @override
  State<SakaTrigger> createState() => _SakaTriggerState();
}

class _SakaTriggerState extends State<SakaTrigger> {
  String _onScreenText = 'Ask me anything';

  @override
  void initState() {
    super.initState();
    SakaHandler.connectAndListen(
      (text) {
        setState(() {
          _onScreenText = text;
        });
      },
      (text) {
        setState(() {
          _onScreenText = text;
        });
      },
      (text) {
        setState(() {
          _onScreenText = text;
        });
      },
      () {
        if (mounted) {
          Navigator.pop(context);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ask Saka'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(child: Text(_onScreenText)),
      ),
    );
  }
}
