import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note.dart';
import '../ui/theme.dart';

class ExportService {
  static void showShareSheet(BuildContext context, Note note) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          color: AppTheme.pureBlack.withOpacity(0.7),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Share & Export',
                  style: AppTheme.headingLarge(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                _buildGlassSheetButton(
                  context: context,
                  icon: Icons.share,
                  label: 'Share to Apps',
                  onTap: () => shareToApps(note),
                ),
                const SizedBox(height: 12),
                _buildGlassSheetButton(
                  context: context,
                  icon: Icons.picture_as_pdf,
                  label: 'Export as PDF',
                  onTap: () => exportAsPDF(note),
                ),
                const SizedBox(height: 12),
                _buildGlassSheetButton(
                  context: context,
                  icon: Icons.article,
                  label: 'Export as Word (.doc)',
                  onTap: () => exportAsDOC(note),
                ),
                const SizedBox(height: 12),
                _buildGlassSheetButton(
                  context: context,
                  icon: Icons.description,
                  label: 'Copy as Markdown',
                  onTap: () {
                    final md = formatAsMarkdown(note);
                    Clipboard.setData(ClipboardData(text: md));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Markdown copied to clipboard'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildGlassSheetButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: AppTheme.liquidGlassDecoration(radius: 20),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.vibrantOrange, size: 24),
            const SizedBox(width: 16),
            Text(label, style: AppTheme.bodyLarge(color: AppTheme.white)),
            const Spacer(),
            Icon(
              Icons.chevron_right,
              color: AppTheme.white.withOpacity(0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  static String getPlainText(String content) {
    try {
      if (content.startsWith('[{"insert"')) {
        final List<dynamic> json = jsonDecode(content);
        final buffer = StringBuffer();
        for (var item in json) {
          if (item is Map && item.containsKey('insert')) {
            buffer.write(item['insert']);
          }
        }
        return buffer.toString();
      }
    } catch (_) {}
    return content;
  }

  static String formatAsMarkdown(Note note) {
    final buffer = StringBuffer();
    buffer.writeln('# ${note.title.isEmpty ? "Untitled" : note.title}');
    buffer.writeln();
    if (note.tags.isNotEmpty) {
      buffer.writeln('Tags: ${note.tags.map((t) => '#$t').join(' ')}');
      buffer.writeln();
    }
    buffer.writeln(getPlainText(note.content));
    return buffer.toString();
  }

  static Future<void> exportAsPDF(Note note) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Text(
                note.title.isEmpty ? "Untitled" : note.title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 10),
            if (note.tags.isNotEmpty)
              pw.Text(
                'Tags: ${note.tags.map((t) => '#$t').join(' ')}',
                style: const pw.TextStyle(color: PdfColors.grey),
              ),
            pw.SizedBox(height: 20),
            pw.Paragraph(
              text: getPlainText(note.content),
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.Divider(),
            pw.Footer(
              trailing: pw.Text(
                'Exported from Ontic Notes - Page ${context.pageNumber}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${note.title.replaceAll(' ', '_')}.pdf',
    );
  }

  static Future<void> exportAsDOC(Note note) async {
    final buffer = StringBuffer();
    buffer.writeln('Title: ${note.title}');
    buffer.writeln('Created: ${note.createdAt}');
    buffer.writeln('---');
    buffer.writeln(getPlainText(note.content));

    final bytes = utf8.encode(buffer.toString());
    await Printing.sharePdf(
      bytes: Uint8List.fromList(bytes),
      filename: '${note.title.replaceAll(' ', '_')}.doc',
    );
  }

  static Future<void> shareToApps(Note note) async {
    final text = formatAsMarkdown(note);
    await Share.share(
      text,
      subject: note.title.isEmpty ? 'Ontic Note' : note.title,
    );
  }
}
