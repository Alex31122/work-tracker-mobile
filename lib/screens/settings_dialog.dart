import 'package:material_ui/material_ui.dart';
import '../core/api_client.dart';
import '../core/config.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) => const SettingsDialog(),
    );
  }

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late TextEditingController _urlCtrl;
  late TextEditingController _originCtrl;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController();
    _originCtrl = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final url = await AppConfig.getBaseUrl();
    final origin = await AppConfig.getOrigin();
    if (mounted) {
      setState(() {
        _urlCtrl.text = url;
        _originCtrl.text = origin;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final newUrl = AppConfig.normalizeUrl(_urlCtrl.text);
    final newOrigin = AppConfig.normalizeUrl(_originCtrl.text);

    await ApiClient().updateConfig(baseUrl: newUrl, origin: newOrigin);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Conectado a $newUrl')),
      );
    }
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _originCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configuración del Servidor'),
      content: _loading
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'URL del Servidor:',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(
                      hintText: 'https://hectorhv.com',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Header Origin (CSRF):',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _originCtrl,
                    decoration: const InputDecoration(
                      hintText: 'https://hectorhv.com',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.cloud_done_outlined, size: 16),
                        label: const Text('Producción (hectorhv.com)'),
                        onPressed: () {
                          _urlCtrl.text = AppConfig.productionUrl;
                          _originCtrl.text = AppConfig.productionUrl;
                        },
                      ),
                      ActionChip(
                        label: const Text('Localhost'),
                        onPressed: () {
                          _urlCtrl.text = 'http://localhost:3000';
                          _originCtrl.text = 'http://localhost';
                        },
                      ),
                      ActionChip(
                        label: const Text('Emulador Android'),
                        onPressed: () {
                          _urlCtrl.text = 'http://10.0.2.2:3000';
                          _originCtrl.text = 'http://localhost';
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
