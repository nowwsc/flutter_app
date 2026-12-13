import 'package:cuoti_wisdom_tree/services/ocr/ocr_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('解析合法结果并保留逐行置信度', () {
    final result = OcrResult.fromJson({
      'lines': [
        {'text': '  第一行题干  ', 'confidence': 0.92},
        {'text': '第二行', 'confidence': 0.4},
      ],
    });

    expect(result.lines, hasLength(2));
    expect(result.lines.first.text, '第一行题干'); // 去除首尾空白
    expect(result.text, '第一行题干\n第二行');
    expect(result.confidence, closeTo(0.66, 0.001));
  });

  test('置信度低于 0.6 的行被标记为可疑', () {
    final result = OcrResult.fromJson({
      'lines': [
        {'text': '清晰行', 'confidence': 0.9},
        {'text': '模糊行', 'confidence': 0.59},
        {'text': '临界行', 'confidence': 0.6},
      ],
    });

    expect(OcrResult.lowConfidenceThreshold, 0.6);
    expect(result.hasLowConfidence, isTrue);
    expect(result.lowConfidenceLines.map((line) => line.text), ['模糊行']);
    // 等于阈值不算可疑。
    expect(result.lines.last.isLowConfidence, isFalse);
  });

  test('置信度越界被裁剪到 0..1', () {
    final result = OcrResult.fromJson({
      'lines': [
        {'text': '上越界', 'confidence': 1.7},
        {'text': '下越界', 'confidence': -2},
      ],
    });
    expect(result.lines.first.confidence, 1.0);
    expect(result.lines.last.confidence, 0.0);
  });

  test('空文本行被跳过，全空时结果为空', () {
    final result = OcrResult.fromJson({
      'lines': [
        {'text': '   ', 'confidence': 0.9},
      ],
    });
    expect(result.isEmpty, isTrue);
    expect(result.confidence, 0);
  });

  test('结构不符时抛出 OcrSchemaException', () {
    expect(
      () => OcrResult.fromJson({'lines': 'bad'}),
      throwsA(isA<OcrSchemaException>()),
    );
    expect(
      () => OcrResult.fromJson({
        'lines': [
          {'confidence': 0.9},
        ],
      }),
      throwsA(isA<OcrSchemaException>()),
    );
    expect(
      () => OcrResult.fromJson({
        'lines': [
          {'text': '缺置信度'},
        ],
      }),
      throwsA(isA<OcrSchemaException>()),
    );
  });
}
