import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ExportHelper {
  static Future<void> exportToPdf(BuildContext context, String filename,
      List<String> headers, List<List<String>> rows) async {
    try {
      final baseFont = _loadSystemFont('arial.ttf') ?? _loadSystemFont('arialbd.ttf');
      final boldFont = _loadSystemFont('arialbd.ttf') ?? baseFont;

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(
            base: baseFont ?? pw.Font.helvetica(),
            bold: boldFont ?? pw.Font.helveticaBold(),
          ),
          build: (pw.Context context) => [
            pw.Header(level: 0, text: '$filename рўйхати'),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: rows,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey100,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerAlignment: pw.Alignment.centerLeft,
              cellAlignment: pw.Alignment.centerLeft,
              cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            ),
          ],
        ),
      );
      final bytes = await doc.save();
      final dir = await _downloadsDir();
      final file = File('${dir.path}\\$filename.pdf');
      await file.writeAsBytes(bytes, flush: true);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$filename.pdf Downloads сақланди'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Экспорт хатолиги: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  static Future<Directory> _downloadsDir() async {
    final dir = await getDownloadsDirectory();
    if (dir != null) return dir;
    final userProfile = Platform.environment['USERPROFILE'];
    final fallback = userProfile != null
        ? Directory('$userProfile\\Downloads')
        : Directory.current;
    if (!fallback.existsSync()) fallback.createSync(recursive: true);
    return fallback;
  }

  static pw.Font? _loadSystemFont(String name) {
    try {
      final candidates = [
        'C:\\Windows\\Fonts\\$name',
        'C:\\WINDOWS\\Fonts\\$name',
      ];
      for (final path in candidates) {
        final f = File(path);
        if (f.existsSync()) {
          final bytes = f.readAsBytesSync();
          return pw.Font.ttf(ByteData.view(bytes.buffer));
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
