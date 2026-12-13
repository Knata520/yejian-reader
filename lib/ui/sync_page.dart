import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../app.dart';
import '../data/database.dart';
import '../services/lan_sync.dart';
import '../services/sync_store.dart';

class SyncPage extends ConsumerStatefulWidget {
  const SyncPage({super.key});
  @override
  ConsumerState<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends ConsumerState<SyncPage> {
  final _address = TextEditingController();
  final _code = TextEditingController();
  late final _app = ref.read(servicesProvider);
  bool _busy = false;
  bool _found = false;
  List<LanPeer> _peers = [];
  List<String> _addresses = [];
  String? _displayIp;
  String? _status;
  PullProgress? _pullProgress;

  @override
  void initState() {
    super.initState();
    if (_app.receiver.port case final port?) {
      unawaited(_loadAddresses(port));
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || _app.syncBusy.value) return;
    _app.syncBusy.value = true;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      await action();
    } on Object catch (error) {
      if (mounted) setState(() => _status = '操作失败 · $error');
    } finally {
      _app.syncBusy.value = false;
      if (mounted) {
        setState(() {
          _busy = false;
          _pullProgress = null;
        });
      }
    }
  }

  Future<void> _receive() => _run(() async {
    final receiver = _app.receiver;
    if (receiver.port != null) {
      await receiver.close();
      if (mounted) setState(() => _displayIp = null);
      return;
    }
    await receiver.start();
    if (receiver.port case final port?) await _loadAddresses(port);
  });

  Future<void> _loadAddresses(int port) async {
    List<String> addresses;
    try {
      addresses = await _app.receiver.addresses();
    } on SocketException {
      addresses = [];
    }
    if (!mounted || _app.receiver.port != port) return;
    setState(() {
      _addresses = addresses;
      _displayIp = addresses.firstOrNull;
      if (addresses.isEmpty) _status = '请连接 Wi-Fi 或有线局域网';
    });
  }

  Future<void> _discover() => _run(() async {
    final peers = await discoverPeers();
    if (mounted) {
      setState(() {
        _peers = peers;
        _found = true;
      });
    }
  });

  Future<void> _scan() async {
    var delivered = false;
    final controller = MobileScannerController(formats: [BarcodeFormat.qrCode]);
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('扫描配对二维码')),
          body: MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (delivered) return;
              final data = capture.barcodes.firstOrNull?.rawValue;
              if (data == null || !data.startsWith('offlinereader://')) return;
              delivered = true;
              Navigator.pop(context, data);
            },
          ),
        ),
      ),
    );
    await controller.dispose();
    if (!mounted || result == null) return;
    try {
      final peer = LanPeer.parse(result);
      _address.text = '${peer.host}:${peer.port}';
      _code.text = peer.code;
      await _connect();
    } on FormatException catch (error) {
      setState(() => _status = error.message);
    }
  }

  Future<void> _connect() => _run(() async {
    final peer = LanPeer.parse(_address.text, _code.text);
    final okay = await _app.client.synchronize(peer, (conflicts, titles) {
      if (!mounted) return Future.value(null);
      return showDialog<Map<String, bool>>(
        context: context,
        barrierDismissible: false,
        builder: (context) =>
            ConflictDialog(conflicts: conflicts, titles: titles),
      );
    });
    final failedCovers = _app.client.failedCoverCount;
    if (mounted) {
      setState(
        () => _status = !okay
            ? '已取消同步'
            : failedCovers == 0
            ? '元数据与封面同步完成'
            : '元数据同步完成，$failedCovers 张封面同步失败，可重新同步',
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final receiver = _app.receiver;
    final address = _displayIp;
    final receiving = receiver.port != null;
    final connected = _app.client.peer;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 950),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
          children: [
            Text(
              '局域网同步',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            if (_pullProgress case final progress?)
              PullProgressIndicator(progress: progress)
            else if (_busy)
              const LinearProgressIndicator(),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(_status!),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 14,
                      runSpacing: 7,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '接收同步',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _receive,
                          icon: Icon(
                            receiving
                                ? Icons.stop_circle_outlined
                                : Icons.wifi_tethering,
                          ),
                          label: Text(receiving ? '关闭接收' : '开启接收'),
                        ),
                      ],
                    ),
                    if (receiving && address != null) ...[
                      const SizedBox(height: 12),
                      DropdownButton<String>(
                        value: address,
                        onChanged: (value) =>
                            setState(() => _displayIp = value),
                        items: [
                          for (final ip in _addresses)
                            DropdownMenuItem(
                              value: ip,
                              child: Text('$ip:${receiver.port}'),
                            ),
                        ],
                      ),
                      SelectableText(
                        '配对码  ${receiver.code}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '有效期至 ${TimeOfDay.fromDateTime(receiver.expires!).format(context)}',
                      ),
                      const SizedBox(height: 8),
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(5),
                        child: QrImageView(
                          data: LanPeer(
                            address,
                            receiver.port!,
                            code: receiver.code,
                          ).qr,
                          size: 158,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 11),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '连接同一局域网的设备',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 9,
                      runSpacing: 7,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _discover,
                          icon: const Icon(Icons.radar),
                          label: const Text('查找设备'),
                        ),
                        if (Platform.isAndroid)
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _scan,
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('扫描二维码'),
                          ),
                      ],
                    ),
                    if (_found && _peers.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('未发现设备，可扫码或手动输入地址'),
                      ),
                    for (final peer in _peers)
                      ListTile(
                        leading: const Icon(Icons.devices_outlined),
                        title: Text('${peer.host}:${peer.port}'),
                        onTap: () =>
                            _address.text = '${peer.host}:${peer.port}',
                      ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _address,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: '设备 IP:端口',
                        hintText: '192.168.1.20:47800',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: '6 位配对码',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _busy ? null : _connect,
                      icon: const Icon(Icons.sync),
                      label: const Text('同步书库'),
                    ),
                  ],
                ),
              ),
            ),
            if (connected != null) ...[
              const SizedBox(height: 11),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '已连接 ${connected.host}:${connected.port}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        onPressed: _busy
                            ? null
                            : () => _run(() async {
                                final count = await _app.client.pullAll(
                                  onProgress: (progress) {
                                    if (mounted) {
                                      setState(() => _pullProgress = progress);
                                    }
                                  },
                                );
                                if (mounted) {
                                  setState(() => _status = '已拉取 $count 本缺失书籍');
                                }
                              }),
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: const Text('拉取全部缺失书籍'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PullProgressIndicator extends StatelessWidget {
  const PullProgressIndicator({super.key, required this.progress});
  final PullProgress progress;

  @override
  Widget build(BuildContext context) {
    final (
      current: current,
      total: total,
      title: title,
      receivedBytes: received,
      totalBytes: length,
    ) = progress;
    String megabytes(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);
    final amount = length == null
        ? '${megabytes(received)} MB'
        : '${megabytes(received)} / ${megabytes(length)} MB';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: length == null
              ? null
              : (current - 1 + (received / length).clamp(0.0, 1.0)) / total,
        ),
        const SizedBox(height: 4),
        Text('正在拉取 $current/$total · $title（$amount）'),
      ],
    );
  }
}

class ConflictDialog extends StatefulWidget {
  const ConflictDialog({
    super.key,
    required this.conflicts,
    required this.titles,
  });
  final List<ProgressConflict> conflicts;
  final Map<String, String> titles;
  @override
  State<ConflictDialog> createState() => _ConflictDialogState();
}

class _ConflictDialogState extends State<ConflictDialog> {
  final _choices = <String, bool>{};

  String _details(BuildContext context, ReadingProgress progress) {
    final time = progress.updatedAt.toLocal();
    return '${(progress.percent * 100).toStringAsFixed(1)}% · ${time.month}/${time.day} '
        '${TimeOfDay.fromDateTime(time).format(context)}';
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('选择保留的阅读进度'),
    content: SizedBox(
      width: 510,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in widget.conflicts) ...[
              Padding(
                padding: const EdgeInsets.only(top: 7, bottom: 5),
                child: Text(
                  widget.titles[item.hash] ?? '书籍',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text('本机 ${_details(context, item.local)}'),
                    selected: _choices[item.hash] == false,
                    onSelected: (_) =>
                        setState(() => _choices[item.hash] = false),
                  ),
                  ChoiceChip(
                    label: Text('对端 ${_details(context, item.remote)}'),
                    selected: _choices[item.hash] == true,
                    onSelected: (_) =>
                        setState(() => _choices[item.hash] = true),
                  ),
                ],
              ),
              const Divider(),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('取消同步'),
      ),
      FilledButton(
        onPressed: _choices.length != widget.conflicts.length
            ? null
            : () => Navigator.pop(context, _choices),
        child: const Text('确认同步'),
      ),
    ],
  );
}
