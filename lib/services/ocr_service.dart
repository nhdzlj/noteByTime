import 'dart:io';
import 'package:google_ml_kit/google_ml_kit.dart';

class OcrService {
  final TextDetector _textRecognizer = GoogleMlKit.vision.textDetector();

  /// 从图片中提取文字并尝试解析名称、价格、日期
  Future<Map<String, String?>> parseTextFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognisedText = await _textRecognizer.processImage(inputImage);
    final fullText = recognisedText.text;

    String? foundPrice;
    String? foundDate;
    String? foundName;

    // 简单正则尝试提取价格
    final priceReg = RegExp(r'((?:¥|￥)?\s?\d+[,.]?\d{0,2})');
    final priceMatch = priceReg.firstMatch(fullText);
    if (priceMatch != null) {
      foundPrice = priceMatch
          .group(1)
          ?.replaceAll('¥', '')
          .replaceAll('￥', '')
          .trim();
    }

    // 简单日期匹配 YYYY-MM-DD / DD/MM/YYYY / Chinese formats
    final dateReg = RegExp(
      r'(\d{4}[-/]\d{1,2}[-/]\d{1,2}|\d{1,2}[./]\d{1,2}[./]\d{2,4})',
    );
    final dateMatch = dateReg.firstMatch(fullText);
    if (dateMatch != null) {
      foundDate = dateMatch.group(1);
    }

    // 作为名称，取首行或发票/标签中疑似名称行
    final lines = fullText.split(RegExp(r'\r?\n'))
      ..removeWhere((String s) => s.trim().isEmpty);
    if (lines.isNotEmpty) {
      foundName = lines.first;
      // 如果首行是发票头，尝试下几行
      if (foundName != null && foundName.toLowerCase().contains('invoice')) {
        if (lines.length > 1) foundName = lines[1];
      }
    }

    return {
      'name': foundName,
      'price': foundPrice,
      'date': foundDate,
    };
  }

  void dispose() {
    _textRecognizer.close();
  }
}
