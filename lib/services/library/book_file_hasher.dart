import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;

abstract interface class BookFileHasher {
  Future<String> sha256(String filePath);
}

class CryptoBookFileHasher implements BookFileHasher {
  const CryptoBookFileHasher();

  @override
  Future<String> sha256(String filePath) async {
    final digestSink = _DigestSink();
    final input = crypto.sha256.startChunkedConversion(digestSink);
    await for (final chunk in File(filePath).openRead()) {
      input.add(chunk);
    }
    input.close();

    final digest = digestSink.value;
    if (digest == null) {
      throw StateError('No digest produced for $filePath.');
    }
    return digest.toString();
  }
}

class _DigestSink implements Sink<crypto.Digest> {
  crypto.Digest? value;

  @override
  void add(crypto.Digest data) => value = data;

  @override
  void close() {}
}
