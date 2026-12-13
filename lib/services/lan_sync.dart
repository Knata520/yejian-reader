import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:uuid/uuid.dart';

import '../data/database.dart';
import 'library_storage.dart';
import 'sync_store.dart';

const _port = 47800;
const _discoveryPort = 47801;
const _discoveryRequest = 'offline-reader/1 discover';
const _jsonLimit = 24 * 1024 * 1024;
const _coverLimit = 8 * 1024 * 1024;

bool isLanIp(String host) {
  final ip = InternetAddress.tryParse(host);
  if (ip == null || ip.type != InternetAddressType.IPv4) return false;
  final a = ip.rawAddress;
  return ip.isLoopback ||
      a[0] == 10 ||
      (a[0] == 172 && a[1] >= 16 && a[1] < 32) ||
      (a[0] == 192 && a[1] == 168) ||
      (a[0] == 169 && a[1] == 254);
}

class LanPeer {
  const LanPeer(this.host, this.port, {this.code = ''});
  final String host;
  final int port;
  final String code;

  Uri get uri => Uri.http('$host:$port');
  String get qr => Uri(
    scheme: 'offlinereader',
    host: host,
    port: port,
    path: '/pair',
    queryParameters: {'code': code},
  ).toString();

  static LanPeer parse(String address, [String inputCode = '']) {
    final text = address.trim();
    final uri = Uri.tryParse(text.contains('://') ? text : 'http://$text');
    final code = inputCode.trim().isEmpty
        ? uri?.queryParameters['code'] ?? ''
        : inputCode.trim();
    if (uri == null ||
        !['offlinereader', 'http'].contains(uri.scheme) ||
        !isLanIp(uri.host) ||
        uri.userInfo.isNotEmpty ||
        !['', '/', '/pair'].contains(uri.path) ||
        uri.hasFragment ||
        uri.port < 1 ||
        uri.port > 65535 ||
        !RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const FormatException('请输入局域网 IPv4 地址、端口和 6 位配对码');
    }
    return LanPeer(uri.host, uri.hasPort ? uri.port : _port, code: code);
  }
}

Future<List<InternetAddress>> _lanInterfaces() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
    includeLinkLocal: true,
  );
  final cellular = RegExp(
    r'^(ccmni|rmnet|r_rmnet|pdp|wwan|cellular)',
    caseSensitive: false,
  );
  final addresses = {
    for (final interface in interfaces)
      if (!Platform.isAndroid || !cellular.hasMatch(interface.name))
        for (final address in interface.addresses)
          if (isLanIp(address.address) && !address.isLoopback)
            address.address: address,
  }.values;
  return [
    ...addresses.where((address) => !address.isLinkLocal),
    ...addresses.where((address) => address.isLinkLocal),
  ];
}

Future<List<String>> lanAddresses() async =>
    (await _lanInterfaces()).map((address) => address.address).toList();

Future<List<LanPeer>> discoverPeers() async {
  final sockets = <RawDatagramSocket>[];
  final peers = <String, LanPeer>{};
  final addresses = await _lanInterfaces();
  final self = addresses.map((address) => address.address).toSet();
  final broadcast = InternetAddress('255.255.255.255');
  final message = utf8.encode(_discoveryRequest);

  void record(Datagram datagram) {
    final host = datagram.address.address;
    if (!isLanIp(host) || self.contains(host)) return;
    try {
      final data = jsonDecode(utf8.decode(datagram.data)) as Map;
      final port = data['port'];
      if (data['type'] == 'offline-reader/1 here' &&
          port is int &&
          port > 0 &&
          port <= 65535) {
        peers['$host:$port'] = LanPeer(host, port);
      }
    } on Object {
      // Other LAN traffic may arrive on the discovery socket.
    }
  }

  try {
    // Explicit source addresses keep a VPN or mobile-data default route from
    // taking the broadcast away from the Wi-Fi, hotspot or Ethernet link.
    for (final address in addresses) {
      try {
        final socket = await RawDatagramSocket.bind(address, 0);
        sockets.add(socket);
        socket.broadcastEnabled = true;
        socket.listen((event) {
          if (event != RawSocketEvent.read) return;
          for (
            var datagram = socket.receive();
            datagram != null;
            datagram = socket.receive()
          ) {
            record(datagram);
          }
        }, onError: (Object _) => socket.close());
      } on SocketException {
        // An interface may disappear between enumeration and binding.
      }
    }
    if (sockets.isEmpty) return [];
    for (final delay in [500, 700, 1000]) {
      for (final socket in sockets) {
        try {
          socket.send(message, broadcast, _discoveryPort);
        } on SocketException {
          // Keep collecting replies on the other interfaces.
        }
      }
      await Future<void>.delayed(Duration(milliseconds: delay));
    }
    return peers.values.toList();
  } finally {
    for (final socket in sockets) {
      socket.close();
    }
  }
}

String _digest(List<int> bytes) => sha256.convert(bytes).toString();
String _signature(
  String code,
  String session,
  String method,
  String path,
  String peer,
  String nonce,
  String digest,
) => Hmac(sha256, utf8.encode('$session:$code'))
    .convert(utf8.encode(jsonEncode([method, path, peer, nonce, digest])))
    .toString();

bool _constantEqual(String a, String b) {
  if (a.length != b.length) return false;
  var value = 0;
  for (var i = 0; i < a.length; i++) {
    value |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return value == 0;
}

Future<List<int>> _read(Stream<List<int>> stream, int limit) async {
  final result = <int>[];
  await for (final chunk in stream) {
    if (result.length + chunk.length > limit) {
      throw const FormatException('同步请求大小超过限制');
    }
    result.addAll(chunk);
  }
  return result;
}

Response _json(Object value, {int status = 200}) => Response(
  status,
  body: jsonEncode(value),
  headers: {'content-type': 'application/json'},
);

class LanReceiver {
  LanReceiver(this.store);
  final SyncStore store;
  HttpServer? _server;
  RawDatagramSocket? _udp;
  final Map<String, ({String id, LibraryManifest value})> _snapshots = {};
  final Set<String> _nonces = {};
  final Map<String, int> _failedAttempts = {};
  final Random _random = Random.secure();
  late String code;
  late String _session;
  DateTime? expires;
  int? get port => _server?.port;
  Future<List<String>> addresses() => lanAddresses();

  Future<void> start({
    int port = _port,
    bool discovery = true,
    InternetAddress? address,
  }) async {
    if (_server != null) return;
    code = _random.nextInt(1000000).toString().padLeft(6, '0');
    _session = const Uuid().v4();
    expires = DateTime.now().add(const Duration(minutes: 12));
    final routes = Router()
      ..get(
        '/pair',
        (_) => DateTime.now().isBefore(expires!)
            ? _json({
                'protocol': 1,
                'session': _session,
                'deviceId': store.deviceId,
              })
            : Response.forbidden('配对已过期'),
      )
      ..get('/manifest', _manifest)
      ..post('/changes', _changes)
      ..get('/book/<hash>', _book)
      ..get('/cover/<hash>', _cover)
      ..put('/cover/<hash>/<digest>', _uploadCover);
    _server = await shelf_io.serve(
      (request) async {
        try {
          return await routes.call(request);
        } on FormatException {
          return Response.badRequest(body: '无效同步请求');
        } on TypeError {
          return Response.badRequest(body: '无效同步数据');
        } on StateError catch (error) {
          return Response(409, body: error.message);
        } on Exception {
          return Response.internalServerError(body: '同步请求失败');
        }
      },
      address ?? InternetAddress.anyIPv4,
      port,
    );
    if (!discovery) return;
    try {
      final udp = _udp = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        _discoveryPort,
        reuseAddress: false,
      );
      final reply = utf8.encode(
        jsonEncode({'type': 'offline-reader/1 here', 'port': _server?.port}),
      );
      udp.listen((event) {
        if (event != RawSocketEvent.read) return;
        for (var item = udp.receive(); item != null; item = udp.receive()) {
          if (isLanIp(item.address.address) &&
              DateTime.now().isBefore(expires!) &&
              ascii.decode(item.data, allowInvalid: true) ==
                  _discoveryRequest) {
            udp.send(reply, item.address, item.port);
          }
        }
      });
    } on SocketException {
      // QR and manual pairing still work when discovery is unavailable.
    }
  }

  Future<void> close() async {
    _udp?.close();
    _udp = null;
    await _server?.close(force: true);
    _server = null;
    _snapshots.clear();
    _nonces.clear();
    _failedAttempts.clear();
  }

  bool _authenticate(Request request, List<int> bytes) {
    final remote =
        (request.context['shelf.io.connection_info'] as HttpConnectionInfo?)
            ?.remoteAddress
            .address;
    if (remote == null ||
        !isLanIp(remote) ||
        DateTime.now().isAfter(expires!) ||
        (_failedAttempts[remote] ?? 0) >= 8 ||
        _nonces.length >= 30000) {
      return false;
    }
    final peer = request.headers['x-reader-device'] ?? '';
    final nonce = request.headers['x-reader-nonce'] ?? '';
    final signature = request.headers['x-reader-signature'] ?? '';
    final valid =
        RegExp(r'^[a-f0-9-]{36}$').hasMatch(peer) &&
        RegExp(r'^[a-f0-9-]{36}$').hasMatch(nonce) &&
        !_nonces.contains(nonce) &&
        _constantEqual(
          signature,
          _signature(
            code,
            _session,
            request.method,
            request.url.path,
            peer,
            nonce,
            _digest(bytes),
          ),
        );
    if (!valid) {
      _failedAttempts.update(
        remote,
        (attempts) => attempts + 1,
        ifAbsent: () => 1,
      );
      return false;
    }
    _nonces.add(nonce);
    return true;
  }

  String _peer(Request request) => request.headers['x-reader-device']!;

  Future<Response> _manifest(Request request) async {
    if (!_authenticate(request, [])) return Response.forbidden('配对失败或已过期');
    final peer = _peer(request);
    final value = await store.snapshot(peer);
    final id = const Uuid().v4();
    _snapshots[peer] = (id: id, value: value);
    return _json({'id': id, 'manifest': value.encode()});
  }

  Future<Response> _changes(Request request) async {
    final bytes = await _read(request.read(), _jsonLimit);
    if (!_authenticate(request, bytes)) return Response.forbidden('配对失败或已过期');
    final input = jsonDecode(utf8.decode(bytes)) as Json;
    final peer = _peer(request);
    final expected = _snapshots[peer];
    if (expected == null || expected.id != input['id']) {
      return Response(409, body: '清单已过期，请重新同步');
    }
    final merged = LibraryManifest.decode(input['manifest'] as Json);
    if (merged.deviceId != peer) return Response.badRequest(body: '设备标识不匹配');
    await store.apply(merged, peer, expected.value);
    _snapshots.remove(peer);
    return _json({'applied': true});
  }

  Future<Response> _book(Request request, String hash) =>
      _file(request, hash, cover: false);
  Future<Response> _cover(Request request, String hash) =>
      _file(request, hash, cover: true);

  Future<Response> _file(
    Request request,
    String hash, {
    required bool cover,
  }) async {
    if (!_authenticate(request, [])) return Response.forbidden('配对失败或已过期');
    if (!LibraryStorage.isHash(hash)) return Response.notFound('');
    final row = await store.storage.store.book(hash);
    if (row == null || row.deleted || (!cover && !row.hasLocalFile)) {
      return Response.notFound('');
    }
    final file = cover
        ? store.storage.coverFile(hash)
        : store.storage.bookFile(hash, row.format);
    if (!await file.exists()) return Response.notFound('');
    return Response.ok(
      file.openRead(),
      headers: {
        'content-type': cover ? 'image/jpeg' : 'application/octet-stream',
        'content-length': (await file.length()).toString(),
      },
    );
  }

  Future<Response> _uploadCover(
    Request request,
    String hash,
    String digest,
  ) async {
    final bytes = await _read(request.read(), _coverLimit);
    if (!_authenticate(request, bytes)) return Response.forbidden('配对失败或已过期');
    if (!LibraryStorage.isHash(hash) || !LibraryStorage.isHash(digest)) {
      return Response.notFound('');
    }
    await store.receiveCover(hash, digest, Stream.value(bytes));
    return _json({'applied': true});
  }
}

typedef ResolveConflicts = Future<Map<String, bool>?> Function(
  List<ProgressConflict> conflicts,
  Map<String, String> titles,
);

typedef PullProgress = ({
  int current,
  int total,
  String title,
  int receivedBytes,
  int? totalBytes,
});

class LanClient {
  LanClient(this.store);
  final SyncStore store;
  LanPeer? peer;
  LibraryManifest? remote;
  int _failedCoverCount = 0;
  int get failedCoverCount => _failedCoverCount;
  late String _session;
  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 5);

  void dispose() => _http.close(force: true);

  Future<HttpClientResponse> _request(
    LanPeer target,
    String path, {
    String method = 'GET',
    List<int> body = const [],
    bool signed = true,
  }) async {
    final request = await _http
        .openUrl(method, target.uri.replace(path: '/$path'))
        .timeout(const Duration(seconds: 8));
    request.followRedirects = false;
    if (signed) {
      final nonce = const Uuid().v4();
      request.headers
        ..set('x-reader-device', store.deviceId)
        ..set('x-reader-nonce', nonce)
        ..set(
          'x-reader-signature',
          _signature(
            target.code,
            _session,
            method,
            path,
            store.deviceId,
            nonce,
            _digest(body),
          ),
        );
    }
    request.contentLength = body.length;
    if (body.isNotEmpty) request.add(body);
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      await response.drain<void>().timeout(const Duration(seconds: 5));
      final code = response.statusCode;
      throw StateError(switch (code) {
        403 => '配对码错误或已过期',
        404 => '对端暂时没有此文件',
        409 => '同步期间数据发生变化，请重新同步',
        _ => '同步请求失败（$code）',
      });
    }
    return response;
  }

  Future<Json> _response(HttpClientResponse response) async => jsonDecode(
    utf8.decode(
      await _read(response.timeout(const Duration(seconds: 15)), _jsonLimit),
    ),
  ) as Json;

  Future<bool> synchronize(LanPeer target, ResolveConflicts resolve) async {
    final hello = await _response(
      await _request(target, 'pair', signed: false),
    );
    _session = hello['session'] as String;
    final id = hello['deviceId'] as String;
    if (hello['protocol'] != 1 || id == store.deviceId) {
      throw StateError('请选择另一台使用相同协议的设备');
    }
    final input = await _response(await _request(target, 'manifest'));
    final incoming = LibraryManifest.decode(input['manifest'] as Json);
    if (incoming.deviceId != id) throw StateError('对端设备发生变化');
    final local = await store.snapshot(id);
    var merged = mergeLibraries(local, incoming);
    if (merged.conflicts.isNotEmpty) {
      final resolved = await resolve(merged.conflicts, {
        for (final book in merged.manifest.books) book.fileHash: book.title,
      });
      if (resolved == null) return false;
      merged = mergeLibraries(local, incoming, takeRemote: resolved);
      if (merged.conflicts.isNotEmpty) return false;
    }
    final manifest = merged.manifest;
    await _response(
      await _request(
        target,
        'changes',
        method: 'POST',
        body: utf8.encode(
          jsonEncode({'id': input['id'], 'manifest': manifest.encode()}),
        ),
      ),
    );
    await store.apply(manifest, id, local);
    peer = target;
    remote = incoming;
    _failedCoverCount = 0;
    for (final book in manifest.books) {
      final hash = book.fileHash;
      final digest = manifest.covers[hash];
      if (book.deleted || digest == null) continue;
      try {
        if (incoming.covers[hash] == digest && local.covers[hash] != digest) {
          final response = await _request(target, 'cover/$hash');
          await store.receiveCover(
            hash,
            digest,
            response.timeout(const Duration(seconds: 20)),
          );
        } else if (local.covers[hash] == digest &&
            incoming.covers[hash] != digest) {
          final bytes = await store.storage.coverFile(hash).readAsBytes();
          await _response(
            await _request(
              target,
              'cover/$hash/$digest',
              method: 'PUT',
              body: bytes,
            ),
          );
        }
      } on Object catch (error) {
        if (error is! Exception && error is! StateError) rethrow;
        _failedCoverCount++;
      }
    }
    return true;
  }

  bool canPull(String hash) =>
      peer != null && remote?.available.contains(hash) == true;

  Future<void> pull(
    String hash, {
    void Function(PullProgress)? onProgress,
  }) async {
    if (!canPull(hash)) throw StateError('请先同步持有此书的设备');
    final book = await store.storage.store.book(hash);
    if (book == null || book.deleted) throw StateError('请先同步书库记录');
    await _pullBook(book, 1, 1, onProgress);
  }

  Future<void> _pullBook(
    Book book,
    int current,
    int total,
    void Function(PullProgress)? onProgress,
  ) async {
    final target = peer;
    final hash = book.fileHash;
    if (target == null || !canPull(hash)) throw StateError('请先同步持有此书的设备');
    final response = await _request(target, 'book/$hash');
    final totalBytes = response.contentLength > 0
        ? response.contentLength
        : null;
    var receivedBytes = 0;
    void report() => onProgress?.call((
      current: current,
      total: total,
      title: book.title,
      receivedBytes: receivedBytes,
      totalBytes: totalBytes,
    ));

    final stream = response.timeout(const Duration(seconds: 30));
    final sinceReport = Stopwatch()..start();
    report();
    await store.receiveBook(
      hash,
      stream.map((chunk) {
        receivedBytes += chunk.length;
        if (receivedBytes != totalBytes &&
            sinceReport.elapsedMilliseconds >= 80) {
          report();
          sinceReport.reset();
        }
        return chunk;
      }),
    );
    report();
  }

  Future<int> pullAll({void Function(PullProgress)? onProgress}) async {
    final snapshot = remote;
    if (snapshot == null) throw StateError('请先连接并同步设备');
    final missing = <Book>[];
    for (final hash in snapshot.available) {
      final book = await store.storage.store.book(hash);
      if (book == null || book.deleted || book.hasLocalFile) continue;
      missing.add(book);
    }
    for (var i = 0; i < missing.length; i++) {
      await _pullBook(missing[i], i + 1, missing.length, onProgress);
    }
    return missing.length;
  }
}
