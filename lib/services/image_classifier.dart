import 'dart:io';

/// 简易图片分类器占位，未来可替换为 TFLite/云端模型
class ImageClassifier {
  /// 根据文件名/路径或图片简单规则推断类别
  Future<String> classifyImage(File image) async {
    final name = image.path.toLowerCase();
    if (name.contains('shoe') || name.contains('鞋')) return 'Clothing';
    if (name.contains('phone') || name.contains('耳机')) return 'Electronics';
    if (name.contains('book') || name.contains('书')) return 'Books';
    return 'General';
  }
}
