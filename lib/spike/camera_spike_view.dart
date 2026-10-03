// THROWAWAY (task 1.1): not part of the architecture, deleted after the decision.
import 'dart:io';

import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

/// Words that suggest "this is a page with writing" in ML Kit's base label map (lower case, substring match).
/// The spike shows the raw labels too: the real set is chosen from what the phone actually prints.
const _pageWords = ['text', 'paper', 'document', 'handwriting', 'writing', 'font', 'notebook', 'book'];

class _Run {
  _Run(this.line);
  final String line;
}

class CameraSpikeView extends StatefulWidget {
  const CameraSpikeView({super.key});

  @override
  State<CameraSpikeView> createState() => _CameraSpikeViewState();
}

class _CameraSpikeViewState extends State<CameraSpikeView> {
  final _runs = <_Run>[];
  final _labeler = ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.2));
  String? _path;
  String? _error;
  bool _busy = false;

  Future<void> _scan(ScannerSource source) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final total = Stopwatch()..start();
      final pictures = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        scannerSource: source,
      );
      if (pictures == null || pictures.isEmpty) {
        setState(() => _error = 'ألغى المستخدم');
        return;
      }
      final path = pictures.first;
      final file = File(path);
      final bytes = await file.readAsBytes();
      final image = await decodeImageFromList(bytes);

      final labelWatch = Stopwatch()..start();
      final labels = await _labeler.processImage(InputImage.fromFilePath(path));
      labelWatch.stop();
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));

      final compressWatch = Stopwatch()..start();
      final small = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: 1600,
        minHeight: 1600,
        quality: 80,
      );
      compressWatch.stop();

      final pageLike = labels.any(
        (l) => l.confidence >= 0.5 && _pageWords.any((w) => l.label.toLowerCase().contains(w)),
      );
      final top = labels.take(8).map((l) => '${l.label} ${(l.confidence * 100).round()}%').join('، ');
      final line = [
        'الحجم: ${(bytes.length / 1024).round()}KB (${image.width}x${image.height})',
        'بعد الضغط: ${small == null ? '؟' : '${(small.length / 1024).round()}KB'} في ${compressWatch.elapsedMilliseconds}ms',
        'التصنيف: ${labelWatch.elapsedMilliseconds}ms',
        'الحكم: ${pageLike ? 'تبدو صفحة' : 'لا تبدو صفحة'}',
        'التسميات: ${top.isEmpty ? '(لا شيء فوق 20%)' : top}',
        'المجموع بعد المسح: ${total.elapsedMilliseconds}ms',
      ].join('\n');
      setState(() {
        _path = path;
        _runs.insert(0, _Run(line));
      });
    } on CunningDocumentScannerException catch (e) {
      setState(() => _error = 'خطأ الماسح: ${e.code} ${e.message}');
    } catch (e) {
      setState(() => _error = 'خطأ: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _labeler.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('تجربة الكاميرا (مؤقتة)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'جرّب 10 صور: صفحة دفتر بخط اليد، صفحة فارغة، كتاب مطبوع، وجه، منظر، شاشة. ثم انسخ النتائج وأرسلها.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _scan(ScannerSource.camera),
                  icon: const Icon(Icons.document_scanner),
                  label: const Text('امسح بالكاميرا'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _scan(ScannerSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('من المعرض'),
                ),
              ),
            ],
          ),
          if (_busy) const Padding(padding: EdgeInsets.all(16), child: LinearProgressIndicator()),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: TextStyle(color: cs.error)),
            ),
          if (_path != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(_path!), height: 240, fit: BoxFit.contain),
              ),
            ),
          const SizedBox(height: 12),
          if (_runs.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                final all = _runs.reversed
                    .toList()
                    .asMap()
                    .entries
                    .map((e) => 'تجربة ${e.key + 1}\n${e.value.line}')
                    .join('\n\n');
                Clipboard.setData(ClipboardData(text: all));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('تم نسخ كل النتائج')));
              },
              icon: const Icon(Icons.copy),
              label: const Text('انسخ كل النتائج'),
            ),
          for (var i = 0; i < _runs.length; i++)
            Card(
              margin: const EdgeInsets.only(top: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('تجربة ${_runs.length - i}\n${_runs[i].line}'),
              ),
            ),
        ],
      ),
    );
  }
}
