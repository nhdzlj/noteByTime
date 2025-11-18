import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notebytime_app/models/purchase_item.dart';
import 'package:notebytime_app/providers/purchase_provider.dart';
import 'package:notebytime_app/services/image_classifier.dart';
import 'package:notebytime_app/services/ocr_service.dart';
import 'package:provider/provider.dart';

class EntryPage extends StatefulWidget {
  const EntryPage({super.key});

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  DateTime _pickedDate = DateTime.now();
  int _durationDays = 30;
  String _category = 'General';
  File? _image;

  final _ocr = OcrService();
  final _classifier = ImageClassifier();

  Future<void> _pickImage(ImageSource src) async {
    final p = ImagePicker();
    final file = await p.pickImage(source: src, imageQuality: 80);
    if (file == null) return;
    setState(() {
      _image = File(file.path);
    });

    // run OCR and classification
    final results = await _ocr.parseTextFromImage(_image!);
    if (results['name'] != null) _nameCtrl.text = results['name']!;
    if (results['price'] != null) _priceCtrl.text = results['price']!;
    if (results['date'] != null) {
      try {
        _pickedDate = DateTime.parse(results['date']!);
      } catch (_) {}
    }
    final cat = await _classifier.classifyImage(_image!);
    setState(() {
      _category = cat;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _ocr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<PurchaseProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('添加购买')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_image != null)
                Image.file(_image!, height: 180, fit: BoxFit.cover),
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('拍照'),
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('上传'),
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: '商品名称'),
                validator: (v) => v == null || v.isEmpty ? '请输入商品名称' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: '价格（元）'),
                validator: (v) =>
                    v == null || double.tryParse(v) == null ? '请输入有效价格' : null,
              ),
              const SizedBox(height: 8),
              ListTile(
                title: const Text('购买日期'),
                subtitle: Text('${_pickedDate.toLocal()}'.split(' ')[0]),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _pickedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _pickedDate = d);
                },
              ),
              TextFormField(
                initialValue: _durationDays.toString(),
                decoration: const InputDecoration(labelText: '使用周期（天）'),
                keyboardType: const TextInputType.numberWithOptions(),
                onChanged: (v) =>
                    _durationDays = int.tryParse(v) ?? _durationDays,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: ['General', 'Clothing', 'Electronics', 'Books', 'Food']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'General'),
                decoration: const InputDecoration(labelText: '类别'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final name = _nameCtrl.text.trim();
                  final price = double.parse(_priceCtrl.text.trim());
                  final p = PurchaseItem(
                    name: name,
                    price: price,
                    purchaseDate: _pickedDate,
                    durationDays: _durationDays,
                    category: _category,
                    imagePath: _image?.path,
                  );
                  await prov.addPurchase(p);
                  if (mounted) Navigator.pop(context);
                },
                child: const Text('保存'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
