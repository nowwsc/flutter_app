import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../domain/sync_change.dart';
import '../domain/sync_exception.dart';

/// 同步包编解码：PBKDF2 派生密钥，AES-256-GCM 加密并校验完整性。
class SyncCodec {
  SyncCodec({this.iterations = 120000, Random? random})
    : _random = random ?? Random.secure();

  final int iterations;
  final Random _random;

  static const _magic = 'CTSYNC1';
  static const _saltLength = 16;
  static const _nonceLength = 12;

  Future<Uint8List> encode(SyncPackage package, String passphrase) async {
    final salt = _randomBytes(_saltLength);
    final nonce = _randomBytes(_nonceLength);
    final key = await _deriveKey(passphrase, salt);
    final secretBox = await AesGcm.with256bits().encrypt(
      utf8.encode(jsonEncode(package.toJson())),
      secretKey: key,
      nonce: nonce,
    );

    return (BytesBuilder()
          ..add(utf8.encode(_magic))
          ..add(salt)
          ..add(nonce)
          ..add(secretBox.cipherText)
          ..add(secretBox.mac.bytes))
        .takeBytes();
  }

  Future<SyncPackage> decode(Uint8List bytes, String passphrase) async {
    final headerLength = _magic.length;
    final minimumLength = headerLength + _saltLength + _nonceLength + 16;
    if (bytes.length < minimumLength) {
      throw const SyncException('同步包不完整或格式不正确');
    }

    final header = utf8.decode(
      bytes.sublist(0, headerLength),
      allowMalformed: true,
    );
    if (header != _magic) {
      throw const SyncException('这不是本应用的同步包');
    }

    final saltStart = headerLength;
    final nonceStart = saltStart + _saltLength;
    final cipherStart = nonceStart + _nonceLength;
    final tagStart = bytes.length - 16;
    final salt = bytes.sublist(saltStart, nonceStart);
    final nonce = bytes.sublist(nonceStart, cipherStart);
    final secretBox = SecretBox(
      bytes.sublist(cipherStart, tagStart),
      nonce: nonce,
      mac: Mac(bytes.sublist(tagStart)),
    );

    try {
      final plain = await AesGcm.with256bits().decrypt(
        secretBox,
        secretKey: await _deriveKey(passphrase, salt),
      );
      final decoded = jsonDecode(utf8.decode(plain));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('同步包内容不是对象');
      }
      return SyncPackage.fromJson(decoded);
    } on SecretBoxAuthenticationError {
      throw const SyncException('同步口令不正确，或同步包已损坏');
    } on FormatException catch (error) {
      throw SyncException('同步包内容无法解析：${error.message}', error);
    }
  }

  Future<SecretKey> _deriveKey(String passphrase, List<int> salt) {
    return Pbkdf2.hmacSha256(
      iterations: iterations,
      bits: 256,
    ).deriveKey(secretKey: SecretKey(utf8.encode(passphrase)), nonce: salt);
  }

  Uint8List _randomBytes(int length) {
    return Uint8List.fromList([
      for (var index = 0; index < length; index++) _random.nextInt(256),
    ]);
  }
}
