import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../domain/ai_settings.dart';

class AiSettingsPage extends ConsumerStatefulWidget {
  const AiSettingsPage({super.key});

  @override
  ConsumerState<AiSettingsPage> createState() => _AiSettingsPageState();
}

class _AiSettingsPageState extends ConsumerState<AiSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();

  static const _timeoutOptions = [30, 60, 120, 300];

  AiSettings _settings = const AiSettings();
  String? _originalApiKey;
  String? _keyError;
  double _temperature = 0.2;
  int _timeoutSeconds = 60;
  bool _loading = true;
  bool _saving = false;
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    AiSettings settings = const AiSettings();
    String? key;
    String? keyError;
    try {
      settings = await ref.read(aiSettingsStoreProvider).read();
    } on Object {
      // 配置读取失败时按默认值展示，允许用户直接覆盖保存。
    }
    try {
      key = await ref.read(aiKeyStoreProvider).readKey();
    } on Object catch (error) {
      keyError = '无法读取系统钥匙串：$error';
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _settings = settings;
      _originalApiKey = key;
      _baseUrlController.text = settings.baseUrl;
      _modelController.text = settings.model;
      _apiKeyController.text = key ?? '';
      _temperature = settings.temperature;
      _timeoutSeconds = settings.timeout.inSeconds;
      _keyError = keyError;
      _loading = false;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    final apiKey = _apiKeyController.text.trim();
    final updated = _settings.copyWith(
      baseUrl: _baseUrlController.text.trim(),
      model: _modelController.text.trim(),
      temperature: _temperature,
      timeout: Duration(seconds: _timeoutSeconds),
    );

    try {
      if (apiKey != (_originalApiKey ?? '')) {
        await ref.read(aiKeyStoreProvider).writeKey(apiKey);
      }
      await ref.read(aiSettingsStoreProvider).write(updated);
      ref.invalidate(aiSettingsProvider);
      if (!mounted) {
        return;
      }
      context.pop(true);
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('保存失败：$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('模型服务')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '使用 OpenAI 兼容的 chat completions 接口。'
                      'API Key 仅保存在系统钥匙串，不进入数据库与同步包。',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _baseUrlController,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: '服务地址',
                      hintText: 'https://api.deepseek.com/v1',
                      helperText: '本地 Ollama 填 http://127.0.0.1:11434/v1',
                      border: OutlineInputBorder(),
                    ),
                    validator: _validateBaseUrl,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _modelController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: '模型名',
                      hintText: 'deepseek-chat',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return '请填写模型名';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '高级参数',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _TemperatureTile(
                    value: _temperature,
                    onChanged: (value) =>
                        setState(() => _temperature = value),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: _timeoutSeconds,
                    decoration: const InputDecoration(
                      labelText: '单次调用超时',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final seconds in _timeoutOptions)
                        DropdownMenuItem<int>(
                          value: seconds,
                          child: Text('$seconds 秒'),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _timeoutSeconds = value);
                            }
                          },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _apiKeyController,
                    obscureText: _obscureApiKey,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: '留空表示不发送密钥',
                      helperText: '本地模型可不填；云端服务通常必填',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscureApiKey ? '显示密钥' : '隐藏密钥',
                        onPressed: () =>
                            setState(() => _obscureApiKey = !_obscureApiKey),
                        icon: Icon(
                          _obscureApiKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (_keyError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _keyError!,
                      style: TextStyle(color: colors.error, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('保存'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '保存后立即生效，已抽取的知识点不会重复计费。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String? _validateBaseUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '请填写服务地址';
    }
    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return '请输入 http:// 或 https:// 开头的地址';
    }
    return null;
  }
}

class _TemperatureTile extends StatelessWidget {
  const _TemperatureTile({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('温度'),
              Text(
                value.toStringAsFixed(1),
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: 0,
            max: 1,
            divisions: 10,
            label: value.toStringAsFixed(1),
            onChanged: onChanged,
          ),
          Text(
            '抽取与诊断用低温度（0.2），变式题可提高到 0.7',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
