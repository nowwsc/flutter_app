import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../domain/sync_exception.dart';

abstract interface class WebDavClient {
  Future<void> ensureDirectory(String remotePath);

  Future<List<String>> listFileNames(String remotePath);

  Future<Uint8List> download(String remotePath, String fileName);

  Future<void> upload(String remotePath, String fileName, Uint8List bytes);

  void close();
}

/// 最小可用的 WebDAV 客户端：MKCOL 建目录、PROPFIND 列文件、GET/PUT 读写。
class HttpWebDavClient implements WebDavClient {
  HttpWebDavClient({
    required String baseUrl,
    required String username,
    required String password,
    http.Client? client,
    this.timeout = const Duration(seconds: 30),
  }) : _base = _parseBase(baseUrl),
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       _authorization = _basicAuth(username, password);

  final Uri _base;
  final http.Client _client;
  final bool _ownsClient;
  final String? _authorization;
  final Duration timeout;

  static const _propfindBody =
      '<?xml version="1.0" encoding="utf-8"?>'
      '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/></d:prop>'
      '</d:propfind>';

  @override
  Future<void> ensureDirectory(String remotePath) async {
    final parts = remotePath
        .split('/')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      throw const SyncException('请填写远端同步目录');
    }

    var prefix = '';
    for (final part in parts) {
      prefix = prefix.isEmpty ? part : '$prefix/$part';
      final response = await _send(
        'MKCOL',
        _uri(prefix, directory: true),
      );
      if (!{200, 201, 204, 301, 302, 405}.contains(response.statusCode)) {
        _fail(response, '创建同步目录');
      }
    }
  }

  @override
  Future<List<String>> listFileNames(String remotePath) async {
    final response = await _send(
      'PROPFIND',
      _uri(remotePath, directory: true),
      headers: {
        'Depth': '1',
        'Content-Type': 'application/xml; charset=utf-8',
      },
      body: _propfindBody,
    );
    if (response.statusCode != 200 && response.statusCode != 207) {
      _fail(response, '读取同步目录');
    }

    final XmlDocument document;
    try {
      document = XmlDocument.parse(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
    } on XmlException catch (error) {
      throw SyncException('无法解析 WebDAV 目录列表', error);
    }

    final names = <String>[];
    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.localName.toLowerCase() != 'response') {
        continue;
      }
      final isCollection = element.descendants
          .whereType<XmlElement>()
          .any((node) => node.localName.toLowerCase() == 'collection');
      if (isCollection) {
        continue;
      }
      XmlElement? href;
      for (final node in element.descendants.whereType<XmlElement>()) {
        if (node.localName.toLowerCase() == 'href') {
          href = node;
          break;
        }
      }
      if (href == null) {
        continue;
      }
      final raw = href.innerText.trim();
      if (raw.isEmpty) {
        continue;
      }
      final path = Uri.tryParse(raw)?.path ?? raw;
      final decoded = Uri.decodeComponent(
        path.endsWith('/') ? path.substring(0, path.length - 1) : path,
      );
      final name = decoded.split('/').last;
      if (name.isNotEmpty) {
        names.add(name);
      }
    }
    return names;
  }

  @override
  Future<Uint8List> download(String remotePath, String fileName) async {
    final response = await _send(
      'GET',
      _uri(remotePath, fileName: fileName),
    );
    if (response.statusCode != 200) {
      _fail(response, '下载同步包');
    }
    return response.bodyBytes;
  }

  @override
  Future<void> upload(
    String remotePath,
    String fileName,
    Uint8List bytes,
  ) async {
    final response = await _send(
      'PUT',
      _uri(remotePath, fileName: fileName),
      headers: {'Content-Type': 'application/octet-stream'},
      bytes: bytes,
    );
    if (!{200, 201, 204}.contains(response.statusCode)) {
      _fail(response, '上传同步包');
    }
  }

  @override
  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    String? body,
    Uint8List? bytes,
  }) async {
    final request = http.Request(method, uri)
      ..headers.addAll({'Accept': '*/*'})
      ..headers.addAll(headers ?? {});
    final authorization = _authorization;
    if (authorization != null) {
      request.headers['Authorization'] = authorization;
    }
    if (bytes != null) {
      request.bodyBytes = bytes;
    } else if (body != null) {
      request.body = body;
    }

    try {
      final streamed = await _client.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed);
    } on TimeoutException catch (error) {
      throw SyncException('WebDAV 连接超时，请检查网络', error);
    } on http.ClientException catch (error) {
      throw SyncException('无法连接 WebDAV：${error.message}', error);
    } on SyncException {
      rethrow;
    } on Object catch (error) {
      throw SyncException('WebDAV 请求失败：$error', error);
    }
  }

  Never _fail(http.Response response, String action) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const SyncException('WebDAV 认证失败，请检查用户名与密码');
    }
    if (response.statusCode == 404) {
      throw SyncException('WebDAV $action失败：目录或文件不存在');
    }
    throw SyncException('WebDAV $action失败（HTTP ${response.statusCode}）');
  }

  Uri _uri(String remotePath, {String? fileName, bool directory = false}) {
    final segments = <String>[
      ..._base.pathSegments.where((segment) => segment.isNotEmpty),
      ...remotePath
          .split('/')
          .map((segment) => segment.trim())
          .where((segment) => segment.isNotEmpty),
    ];
    if (fileName != null) {
      segments.add(fileName);
    }
    if (directory) {
      segments.add('');
    }
    return _base.replace(pathSegments: segments, query: null, fragment: null);
  }

  static Uri _parseBase(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw const SyncException('请填写 http:// 或 https:// 开头的 WebDAV 地址');
    }
    return uri;
  }

  static String? _basicAuth(String username, String password) {
    if (username.isEmpty && password.isEmpty) {
      return null;
    }
    return 'Basic ${base64Encode(utf8.encode('$username:$password'))}';
  }
}
