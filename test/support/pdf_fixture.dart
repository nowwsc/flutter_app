import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// 生成带文本层的多页 PDF，每章占两页。
Future<Uint8List> textLayerPdf() async {
  final document = pw.Document();

  const pages = <List<String>>[
    [
      'Chapter 1 Introduction',
      'This chapter introduces the subject and its scope.',
    ],
    ['More introductory material continues on this page.'],
    [
      'Chapter 2 Methods',
      'This chapter describes the methods used in the study.',
    ],
    ['Additional methodological detail appears here.'],
    ['Chapter 3 Results', 'This chapter presents the results of the analysis.'],
    ['Further results and discussion continue on this page.'],
  ];

  for (final lines in pages) {
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              pw.Text(line, style: const pw.TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  return await document.save();
}

/// 三百页带文本层 PDF，每 10 页一章，用于性能基线验收（C01）。
Future<Uint8List> largeTextLayerPdf({
  int pages = 300,
  int pagesPerChapter = 10,
}) async {
  final document = pw.Document();

  for (var page = 0; page < pages; page++) {
    final chapterIndex = page ~/ pagesPerChapter + 1;
    final isChapterStart = page % pagesPerChapter == 0;
    final lines = <String>[
      if (isChapterStart) 'Chapter $chapterIndex Overview',
      'This page contains enough readable text for the text layer baseline, '
          'covering chapter $chapterIndex page ${page + 1} of the document.',
      'Additional explanatory sentences keep the average character count per '
          'page above the scanned-document threshold.',
    ];
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              pw.Text(line, style: const pw.TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  return await document.save();
}

/// 只有图层的扫描版 PDF：没有任何文本层。
Future<Uint8List> scannedPdf() async {
  final document = pw.Document();
  for (var index = 0; index < 3; index++) {
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Container(height: 400, width: 400),
      ),
    );
  }
  return await document.save();
}
