import '../../../services/ocr/ocr_result.dart';
import '../../../services/ocr/ocr_service.dart';

/// 识别错题图片文字。表现层只能经由该用例触达 OCR 能力层，
/// 统一在此处理失败与降级，页面只展示结果与进度。
class RecognizeErrorUseCase {
  const RecognizeErrorUseCase({required this.ocr});

  final OcrService ocr;

  Future<OcrResult> call(String imagePath) async {
    try {
      return await ocr.recognize(imagePath);
    } on OcrException {
      rethrow;
    } on Object catch (error) {
      throw OcrException('识别失败，请重试', cause: error);
    }
  }
}
