import 'dart:convert';
import 'dart:typed_data';

import 'package:cuoti_wisdom_tree/features/sync/data/webdav_client.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _listing = '''<?xml version="1.0" encoding="utf-8"?>
<d:multistatus xmlns:d="DAV:">
  <d:response>
    <d:href>/dav/cuoti-sync/</d:href>
    <d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat>
  </d:response>
  <d:response>
    <d:href>/dav/cuoti-sync/cuoti-sync-a.sync</d:href>
    <d:propstat><d:prop><d:resourcetype/></d:prop></d:propstat>
  </d:response>
  <d:response>
    <d:href>/dav/cuoti-sync/cuoti-sync-b.sync</d:href>
    <d:propstat><d:prop><d:resourcetype/></d:prop></d:propstat>
  </d:response>
</d:multistatus>''';

void main() {
  test('建目录、列文件、上传与下载使用正确的请求', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return switch (request.method) {
        'MKCOL' => http.Response('', 201),
        'PROPFIND' => http.Response(
          _listing,
          207,
          headers: {'content-type': 'application/xml; charset=utf-8'},
        ),
        'PUT' => http.Response('', 201),
        'GET' => http.Response.bytes([1, 2, 3], 200),
        _ => http.Response('', 500),
      };
    });
    final dav = HttpWebDavClient(
      baseUrl: 'https://dav.example.com/dav/',
      username: 'user',
      password: 'secret',
      client: client,
    );

    await dav.ensureDirectory('cuoti-sync');
    expect(requests.single.method, 'MKCOL');
    expect(
      requests.single.url.toString(),
      'https://dav.example.com/dav/cuoti-sync/',
    );
    expect(
      requests.single.headers['Authorization'],
      'Basic ${base64Encode(utf8.encode('user:secret'))}',
    );

    final names = await dav.listFileNames('cuoti-sync');
    expect(names, ['cuoti-sync-a.sync', 'cuoti-sync-b.sync']);
    expect(requests[1].headers['Depth'], '1');

    await dav.upload(
      'cuoti-sync',
      'cuoti-sync-a.sync',
      Uint8List.fromList([9, 8, 7]),
    );
    expect(requests[2].method, 'PUT');
    expect(requests[2].bodyBytes, [9, 8, 7]);

    final bytes = await dav.download('cuoti-sync', 'cuoti-sync-a.sync');
    expect(bytes, [1, 2, 3]);
  });

  test('已存在的目录返回 405 时视为成功', () async {
    final client = MockClient((request) async => http.Response('', 405));
    final dav = HttpWebDavClient(
      baseUrl: 'https://dav.example.com/dav/',
      username: 'user',
      password: 'secret',
      client: client,
    );

    await expectLater(dav.ensureDirectory('cuoti-sync'), completes);
  });

  test('认证失败时提示检查用户名与密码', () async {
    final client = MockClient((request) async => http.Response('', 401));
    final dav = HttpWebDavClient(
      baseUrl: 'https://dav.example.com/dav/',
      username: 'user',
      password: 'wrong',
      client: client,
    );

    expect(
      () => dav.ensureDirectory('cuoti-sync'),
      throwsA(
        isA<SyncException>().having(
          (error) => error.message,
          'message',
          contains('认证失败'),
        ),
      ),
    );
  });

  test('地址非法时不发请求', () {
    expect(
      () => HttpWebDavClient(
        baseUrl: 'ftp://dav.example.com',
        username: 'user',
        password: 'secret',
      ),
      throwsA(isA<SyncException>()),
    );
  });
}
