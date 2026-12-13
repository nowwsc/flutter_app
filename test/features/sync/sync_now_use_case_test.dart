import 'dart:typed_data';

import 'package:cuoti_wisdom_tree/core/db/app_database.dart';
import 'package:cuoti_wisdom_tree/core/db/sync_meta_writer.dart';
import 'package:cuoti_wisdom_tree/core/db/tables.dart';
import 'package:cuoti_wisdom_tree/features/library/data/book_repository.dart';
import 'package:cuoti_wisdom_tree/features/library/domain/book.dart';
import 'package:cuoti_wisdom_tree/features/sync/data/sync_codec.dart';
import 'package:cuoti_wisdom_tree/features/sync/data/sync_delta_store.dart';
import 'package:cuoti_wisdom_tree/features/sync/data/webdav_client.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_change.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_exception.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_now_use_case.dart';
import 'package:cuoti_wisdom_tree/features/sync/domain/sync_settings.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

class _FakeSettingsStore implements SyncSettingsStore {
  _FakeSettingsStore(this.settings);

  SyncSettings settings;

  @override
  Future<SyncSettings> read() async => settings;

  @override
  Future<void> write(SyncSettings settings) async {
    this.settings = settings;
  }
}

class _FakeSecretStore implements SyncSecretStore {
  _FakeSecretStore({this.passphrase = 'passphrase'});

  String? password = 'dav-password';
  String? passphrase;

  @override
  Future<String?> readPassword() async => password;

  @override
  Future<void> writePassword(String password) async {
    this.password = password;
  }

  @override
  Future<String?> readPassphrase() async => passphrase;

  @override
  Future<void> writePassphrase(String passphrase) async {
    this.passphrase = passphrase;
  }
}

class _FakeWebDavClient implements WebDavClient {
  _FakeWebDavClient(this.files);

  final Map<String, Uint8List> files;
  final List<String> uploaded = [];
  final List<String> ensured = [];
  bool closed = false;

  @override
  Future<void> ensureDirectory(String remotePath) async {
    ensured.add(remotePath);
  }

  @override
  Future<List<String>> listFileNames(String remotePath) async {
    return files.keys.toList();
  }

  @override
  Future<Uint8List> download(String remotePath, String fileName) async {
    final bytes = files[fileName];
    if (bytes == null) {
      throw const SyncException('文件不存在');
    }
    return bytes;
  }

  @override
  Future<void> upload(
    String remotePath,
    String fileName,
    Uint8List bytes,
  ) async {
    files[fileName] = bytes;
    uploaded.add(fileName);
  }

  @override
  void close() {
    closed = true;
  }
}

const _settings = SyncSettings(
  provider: SyncProvider.webdav,
  baseUrl: 'https://dav.example.com/dav/',
  remotePath: 'cuoti-sync',
  username: 'user',
  deviceId: 'device-a',
);

void main() {
  late AppDatabase local;
  late AppDatabase remote;
  late DriftSyncDeltaStore localStore;
  late DriftSyncDeltaStore remoteStore;
  late _FakeWebDavClient client;
  final codec = SyncCodec(iterations: 100);

  setUp(() {
    local = AppDatabase.memory();
    remote = AppDatabase.memory();
    localStore = DriftSyncDeltaStore(local);
    remoteStore = DriftSyncDeltaStore(remote);
    client = _FakeWebDavClient({});
  });

  tearDown(() async {
    await local.close();
    await remote.close();
  });

  SyncNowUseCase buildUseCase({
    SyncSettings settings = _settings,
    _FakeSecretStore? secrets,
  }) {
    return SyncNowUseCase(
      settingsStore: _FakeSettingsStore(settings),
      secretStore: secrets ?? _FakeSecretStore(),
      deltaStore: localStore,
      codec: codec,
      clientFactory: (settings, password) => client,
    );
  }

  test('结构冲突保留本机版本并推送本机变更', () async {
    await DriftBookRepository(local).insertBook(
      NewBook(
        id: 'book-1',
        title: '本机书',
        format: BookFormat.txt,
        filePath: '/local.txt',
        fileHash: 'local-hash',
        createdAt: 100,
      ),
    );
    await DriftBookRepository(remote).insertBook(
      NewBook(
        id: 'book-1',
        title: '远端书',
        format: BookFormat.txt,
        filePath: '/remote.txt',
        fileHash: 'remote-hash',
        createdAt: 200,
      ),
    );
    client.files['cuoti-sync-device-b.sync'] = await codec.encode(
      SyncPackage(
        deviceId: 'device-b',
        exportedAt: 200,
        records: await remoteStore.exportPending(),
      ),
      'passphrase',
    );

    final result = await buildUseCase()();

    expect(result.conflicts, hasLength(1));
    expect(result.conflicts.single.message, contains('本机'));
    expect(result.merged, 0);
    expect(result.pushed, 1);
    expect(
      (await local.select(local.books).get()).single.title,
      '本机书',
    );
    expect(client.uploaded, ['cuoti-sync-device-a.sync']);
    expect(client.closed, isTrue);

    final own = await codec.decode(
      client.files['cuoti-sync-device-a.sync']!,
      'passphrase',
    );
    expect(own.records.single.row?['title'], '本机书');
  });

  test('数据两端修改时合并较新版本并提示冲突', () async {
    await _insertBook(local, id: 'b1');
    await _insertError(local, id: 'e1', bookId: 'b1', question: '本机题');
    await SyncMetaWriter(local).markDirty('error_record', 'e1', at: 100);

    await _insertBook(remote, id: 'b1');
    await _insertError(remote, id: 'e1', bookId: 'b1', question: '远端题');
    await SyncMetaWriter(remote).markDirty('error_record', 'e1', at: 200);

    client.files['cuoti-sync-device-b.sync'] = await codec.encode(
      SyncPackage(
        deviceId: 'device-b',
        exportedAt: 200,
        records: await remoteStore.exportPending(),
      ),
      'passphrase',
    );

    final result = await buildUseCase()();

    expect(result.conflicts, hasLength(1));
    expect(result.conflicts.single.message, contains('较新'));
    expect(result.merged, 1);
    expect(result.pushed, 0);
    expect(client.uploaded, isEmpty);
    expect(
      (await local.select(local.errorRecords).get()).single.question,
      '远端题',
    );
  });

  test('未开启同步或缺少口令时拒绝执行', () async {
    final disabled = buildUseCase(
      settings: _settings.copyWith(provider: SyncProvider.off),
    );
    expect(() => disabled(), throwsA(isA<SyncException>()));

    final noPassphrase = buildUseCase(
      secrets: _FakeSecretStore(passphrase: ''),
    );
    expect(
      () => noPassphrase(),
      throwsA(
        isA<SyncException>().having(
          (error) => error.message,
          'message',
          contains('口令'),
        ),
      ),
    );
  });

  test('跳过自己的同步包与其他文件', () async {
    await _insertBook(local, id: 'b1');
    await SyncMetaWriter(local).markDirty('book', 'b1', at: 100);
    client.files['cuoti-sync-device-a.sync'] = Uint8List.fromList([1, 2, 3]);
    client.files['notes.txt'] = Uint8List.fromList([4, 5]);

    final result = await buildUseCase()();

    expect(result.conflicts, isEmpty);
    expect(result.merged, 0);
    expect(client.uploaded, ['cuoti-sync-device-a.sync']);
  });
}

Future<void> _insertBook(
  AppDatabase db, {
  required String id,
}) {
  return db
      .into(db.books)
      .insert(
        BooksCompanion.insert(
          id: id,
          title: '书 $id',
          format: BookFormatData.txt,
          filePath: '/$id.txt',
          fileHash: 'hash-$id',
          createdAt: 1,
          updatedAt: 1,
        ),
      );
}

Future<void> _insertError(
  AppDatabase db, {
  required String id,
  required String bookId,
  required String question,
}) {
  return db
      .into(db.errorRecords)
      .insert(
        ErrorRecordsCompanion.insert(
          id: id,
          bookId: bookId,
          question: question,
          userAnswer: const Value('A'),
          correctAnswer: const Value('B'),
          inputMethod: InputMethodData.manual,
          occurredAt: 1,
          createdAt: 1,
        ),
      );
}
