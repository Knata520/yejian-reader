import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app.dart';
import '../core/preferences.dart';
import '../services/covers.dart';
import '../services/translation.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _migrating = false;

  void _notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _migrate(AppServices app) async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择书库目录',
    );
    if (path == null || !mounted) return;
    setState(() => _migrating = true);
    try {
      await app.storage.migrate(path);
      _notice('书库已迁移到 ${app.storage.root.path}');
    } on Object catch (error) {
      _notice(error.toString());
    } finally {
      if (mounted) setState(() => _migrating = false);
    }
  }

  Future<void> _apiConfig(
    AppServices app, {
    required String title,
    required String key,
    bool showOpenAiOptions = false,
  }) async {
    final credentials = app.translations.credentials;
    String? current;
    try {
      current = await credentials.read(key: key);
    } on Exception {
      _notice('无法读取系统凭据库');
      return;
    }
    if (!mounted) return;
    var secret = current ?? '';
    var base = app.preferences.string(
      'openAiBase',
      TranslationService.defaultOpenAiBase,
    );
    var model = app.preferences.string(
      'openAiModel',
      TranslationService.defaultOpenAiModel,
    );
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showOpenAiOptions) ...[
                  TextFormField(
                    initialValue: base,
                    onChanged: (value) => base = value,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: 'Base URL'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: model,
                    onChanged: (value) => model = value,
                    decoration: const InputDecoration(labelText: 'Model'),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  initialValue: secret,
                  onChanged: (value) => secret = value,
                  obscureText: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'API Key'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (save != true) return;
    try {
      if (secret.trim().isEmpty) {
        await credentials.delete(key: key);
      } else {
        await credentials.write(key: key, value: secret.trim());
      }
      if (showOpenAiOptions) {
        await app.preferences.setString(
          'openAiBase',
          base.trim().isEmpty
              ? TranslationService.defaultOpenAiBase
              : base.trim(),
        );
        await app.preferences.setString(
          'openAiModel',
          model.trim().isEmpty
              ? TranslationService.defaultOpenAiModel
              : model.trim(),
        );
      }
      _notice('接口配置已保存');
    } on Object {
      _notice('无法写入系统凭据库');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(servicesProvider);
    final prefs = app.preferences;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 32),
          children: [
            Text(
              '设置',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            _section(context, '外观与排版'),
            ReadingOptions(app: app),
            const SizedBox(height: 18),
            _section(context, '存储与封面'),
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('书库位置'),
              subtitle: SelectableText(app.storage.root.path),
              trailing: Platform.isWindows
                  ? OutlinedButton(
                      onPressed: _migrating ? null : () => _migrate(app),
                      child: Text(_migrating ? '正在迁移' : '更改位置'),
                    )
                  : null,
            ),
            SwitchListTile(
              value: prefs.flag('autoCover', true),
              title: const Text('自动搜索在线封面'),
              subtitle: const Text('没有内置封面时，按书名和作者查找'),
              onChanged: (value) => prefs.setFlag('autoCover', value),
            ),
            ListTile(
              title: const Text('Google Books API'),
              subtitle: const Text('配置 Key 后启用 Google Books 封面搜索'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _apiConfig(
                app,
                title: 'Google Books API',
                key: Covers.googleBooksKey,
              ),
            ),
            const SizedBox(height: 18),
            _section(context, '划词翻译'),
            SwitchListTile(
              value: prefs.flag('autoTranslate'),
              title: const Text('选中即翻译'),
              onChanged: (value) => prefs.setFlag('autoTranslate', value),
            ),
            ListTile(
              title: const Text('默认翻译服务'),
              trailing: DropdownButton<Translator>(
                value: app.translations.provider,
                onChanged: (value) {
                  if (value != null) prefs.setString('translator', value.name);
                },
                items: const [
                  DropdownMenuItem(
                    value: Translator.quick,
                    child: Text('快捷翻译'),
                  ),
                  DropdownMenuItem(
                    value: Translator.deepl,
                    child: Text('DeepL'),
                  ),
                  DropdownMenuItem(
                    value: Translator.openAi,
                    child: Text('OpenAI 兼容'),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('目标语言'),
              trailing: DropdownButton<String>(
                value: app.translations.target,
                onChanged: (value) {
                  if (value != null) prefs.setString('targetLang', value);
                },
                items: const [
                  DropdownMenuItem(value: 'ZH', child: Text('简体中文')),
                  DropdownMenuItem(value: 'EN', child: Text('英语')),
                  DropdownMenuItem(value: 'JA', child: Text('日语')),
                  DropdownMenuItem(value: 'FR', child: Text('法语')),
                  DropdownMenuItem(value: 'DE', child: Text('德语')),
                ],
              ),
            ),
            ListTile(
              title: const Text('DeepL API'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _apiConfig(app, title: 'DeepL API', key: 'deeplKey'),
            ),
            ListTile(
              title: const Text('OpenAI 兼容接口'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _apiConfig(
                app,
                title: 'OpenAI 兼容接口',
                key: 'openAiKey',
                showOpenAiOptions: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.all(10),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class ReadingOptions extends StatelessWidget {
  const ReadingOptions({super.key, required this.app, this.isPdf = false});
  final AppServices app;
  final bool isPdf;

  @override
  Widget build(BuildContext context) {
    final prefs = app.preferences;
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) {
        final fonts = <String, String>{
          '': '系统默认',
          if (Platform.isWindows) ...{
            'Microsoft YaHei': '微软雅黑',
            'SimSun': '宋体',
            'Georgia': 'Georgia',
          },
          if (!Platform.isWindows) ...{'sans-serif': '无衬线', 'serif': '衬线'},
          for (final font in prefs.customFonts)
            font: prefs.string('fontName:$font', font),
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('配色'),
              trailing: DropdownButton<ReaderPalette>(
                value: prefs.palette,
                items: const [
                  DropdownMenuItem(
                    value: ReaderPalette.paper,
                    child: Text('白色'),
                  ),
                  DropdownMenuItem(
                    value: ReaderPalette.sepia,
                    child: Text('淡米黄'),
                  ),
                  DropdownMenuItem(value: ReaderPalette.ink, child: Text('黑色')),
                ],
                onChanged: (value) {
                  if (value != null) prefs.setString('palette', value.name);
                },
              ),
            ),
            ListTile(
              title: const Text('翻页方式'),
              trailing: DropdownButton<PageMotion>(
                value: prefs.motion,
                items: const [
                  DropdownMenuItem(
                    value: PageMotion.slide,
                    child: Text('左右滑动'),
                  ),
                  DropdownMenuItem(
                    value: PageMotion.scroll,
                    child: Text('连续滚动'),
                  ),
                  DropdownMenuItem(
                    value: PageMotion.instant,
                    child: Text('无动画'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) prefs.setString('motion', value.name);
                },
              ),
            ),
            if (Platform.isWindows)
              SwitchListTile(
                value: prefs.dualPage,
                title: const Text('宽屏双栏'),
                onChanged: (value) => prefs.setFlag('dualPage', value),
              ),
            if (Platform.isAndroid)
              SwitchListTile(
                value: prefs.flag('volumeKeys'),
                title: const Text('音量键翻页'),
                onChanged: (value) => prefs.setFlag('volumeKeys', value),
              ),
            if (isPdf)
              SwitchListTile(
                value: prefs.flag('pdfFilter', true),
                title: const Text('PDF 深色护眼滤镜'),
                onChanged: (value) => prefs.setFlag('pdfFilter', value),
              ),
            if (!isPdf) ...[
              ListTile(
                title: const Text('字体'),
                trailing: DropdownButton<String>(
                  value: fonts.containsKey(prefs.font) ? prefs.font : '',
                  items: [
                    for (final entry in fonts.entries)
                      DropdownMenuItem(
                        value: entry.key,
                        child: SizedBox(
                          width: 125,
                          child: Text(
                            entry.value,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                  onChanged: (font) {
                    if (font != null) prefs.setString('font', font);
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.font_download_outlined),
                title: const Text('导入字体'),
                subtitle: const Text('TTF 或 OTF'),
                onTap: () async {
                  final selection = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['ttf', 'otf'],
                  );
                  final path = selection?.files.first.path;
                  if (path == null) return;
                  try {
                    await app.importFont(path);
                  } on Object {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('无法载入该字体')));
                    }
                  }
                },
              ),
              _slider('字号', 'fontSize', prefs.fontSize, 12, 42, 30, prefs),
              _slider(
                '行距',
                'lineHeight',
                prefs.lineHeight,
                1.15,
                2.35,
                24,
                prefs,
              ),
              _slider(
                '段距',
                'paragraphGap',
                prefs.paragraphGap,
                0,
                35,
                35,
                prefs,
              ),
            ],
            _slider('页边距', 'margin', prefs.margin, 4, 60, 28, prefs),
          ],
        );
      },
    );
  }

  Widget _slider(
    String title,
    String key,
    double value,
    double min,
    double max,
    int divisions,
    Preferences prefs,
  ) => ListTile(
    title: Text(title),
    trailing: SizedBox(
      width: 190,
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        label: value.toStringAsFixed(key == 'lineHeight' ? 2 : 0),
        onChanged: (value) => prefs.setNumber(key, value),
      ),
    ),
  );
}
