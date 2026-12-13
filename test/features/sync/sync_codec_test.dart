import 'dart:convert';
import 'dart:typed_data';

import 'package:cuoti_wisdom_tree/features/sync/data/sync_codec.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_change.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final codec = SyncCodec(iterations: 100);

  const package = SyncPackage(
    deviceId: 'device-a',
    exportedAt: 100,
    records: [
      SyncRecord(
        entity: 'error_record',
        id: 'e1',
        operation: SyncOperation.upsert,
        updatedAt: 100,
        row: {'id': 'e1', 'question': '机密题干'},
      ),
      SyncRecord(
        entity: 'node',
        id: 'n1',
        operation: SyncOperation.delete,
        updatedAt: 120,
      ),
    ],
  );

  test('同步包加密后可往返解出', () async {
    final bytes = await codec.encode(package, 'passphrase');

    final decoded = await codec.decode(bytes, 'passphrase');

    expect(decoded.deviceId, 'device-a');
    expect(decoded.records, hasLength(2));
    expect(decoded.records.first.row?['question'], '机密题干');
    expect(decoded.records.last.operation, SyncOperation.delete);
  });

  test('同步包不包含明文题干与口令', () async {
    final bytes = await codec.encode(package, 'passphrase');
    final text = utf8.decode(bytes, allowMalformed: true);

    expect(text, isNot(contains('机密题干')));
    expect(text, isNot(contains('passphrase')));
    expect(text, isNot(contains('device-a')));
  });

  test('口令错误时拒绝解包', () async {
    final bytes = await codec.encode(package, 'passphrase');

    expect(
      () => codec.decode(bytes, 'wrong-passphrase'),
      throwsA(isA<SyncException>()),
    );
  });

  test('非本应用的文件给出明确提示', () async {
    final bytes = Uint8List.fromList([
      ...utf8.encode('NOTSYNC'),
      ...List.filled(60, 0),
    ]);

    expect(
      () => codec.decode(bytes, 'passphrase'),
      throwsA(
        isA<SyncException>().having(
          (error) => error.message,
          'message',
          contains('不是本应用'),
        ),
      ),
    );
  });
}
