import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import '../theme.dart';
import 'glass_button.dart';
import 'dart:ui';

class FloatingRichToolbar extends StatelessWidget {
  final QuillController controller;
  final VoidCallback? onInsertTable; // Kept for API compatibility
  final VoidCallback? onInsertImage;
  final VoidCallback? onDraw;
  final VoidCallback? onSignature; // Kept for API compatibility
  final VoidCallback? onUpload; // Kept for API compatibility
  final VoidCallback? onDownload; // Kept for API compatibility

  const FloatingRichToolbar({
    super.key,
    required this.controller,
    this.onInsertTable,
    this.onInsertImage,
    this.onDraw,
    this.onSignature,
    this.onUpload,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            'Select the action',
            style: AppTheme.caption(color: AppTheme.vibrantOrange),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: AppTheme.liquidGlassDecoration(
                radius: 36,
                color: Colors.white.withOpacity(0.05),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildLargeButton(
                    Icons.text_fields,
                    () => _showTypographyMenu(context),
                  ),
                  _buildLargeButton(
                    Icons.content_copy,
                    () => _handleCopy(context),
                  ),
                  _buildLargeButton(Icons.image_outlined, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Image upload coming soon!'),
                      ),
                    );
                  }),
                  _buildLargeButton(Icons.list, () => _toggleList()),
                  _buildLargeButton(Icons.edit, () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Drawing feature coming soon!'),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLargeButton(IconData icon, VoidCallback? onTap) {
    return GlassIconButton(
      onPressed: onTap,
      icon: icon,
      size: 24,
      radius: 24,
      color: AppTheme.white.withOpacity(0.1),
    );
  }

  void _handleCopy(BuildContext context) {
    final selection = controller.selection;
    String textToCopy;
    if (!selection.isCollapsed) {
      final allText = controller.document.toPlainText();
      final start = selection.start;
      final end = selection.end;
      if (start >= 0 && end <= allText.length) {
        textToCopy = allText.substring(start, end);
      } else {
        textToCopy = allText;
      }
    } else {
      textToCopy = controller.document.toPlainText();
    }

    Clipboard.setData(ClipboardData(text: textToCopy));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  void _toggleList() {
    final styles = controller.getSelectionStyle();
    if (styles.attributes.containsKey(Attribute.list.key)) {
      controller.formatSelection(Attribute.clone(Attribute.list, null));
    } else {
      controller.formatSelection(Attribute.ul);
    }
  }

  void _showTypographyMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          color: AppTheme.pureBlack.withOpacity(0.7),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Typography',
                    style: AppTheme.headingMedium(color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  _buildTextStyleItem(
                    context,
                    'Title (H1)',
                    Attribute.h1,
                    24,
                    FontWeight.bold,
                  ),
                  _buildTextStyleItem(
                    context,
                    'Heading (H2)',
                    Attribute.h2,
                    20,
                    FontWeight.bold,
                  ),
                  _buildTextStyleItem(
                    context,
                    'Subheading (H3)',
                    Attribute.h3,
                    18,
                    FontWeight.w600,
                  ),
                  _buildTextStyleItem(
                    context,
                    'Body Text',
                    Attribute.header,
                    16,
                    FontWeight.normal,
                  ), // Unset header
                  const Divider(color: Colors.grey),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.spaceEvenly,
                    children: [
                      _buildFormatAction(
                        Icons.format_bold,
                        'Bold',
                        () => controller.formatSelection(Attribute.bold),
                      ),
                      _buildFormatAction(
                        Icons.format_italic,
                        'Italic',
                        () => controller.formatSelection(Attribute.italic),
                      ),
                      _buildFormatAction(
                        Icons.format_underlined,
                        'Underline',
                        () => controller.formatSelection(Attribute.underline),
                      ),
                      _buildFormatAction(
                        Icons.format_strikethrough,
                        'Strike',
                        () =>
                            controller.formatSelection(Attribute.strikeThrough),
                      ),
                      _buildFormatAction(
                        Icons.code,
                        'Code',
                        () => controller.formatSelection(Attribute.codeBlock),
                      ),
                      _buildFormatAction(
                        Icons.format_quote,
                        'Quote',
                        () => controller.formatSelection(Attribute.blockQuote),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.grey),
                  Text(
                    'Indentation',
                    style: AppTheme.headingSmall(color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildFormatAction(
                        Icons.format_indent_decrease,
                        'Decrease',
                        () => controller.formatSelection(
                          Attribute.clone(Attribute.indentL1, null),
                        ),
                      ),
                      _buildFormatAction(
                        Icons.format_indent_increase,
                        'Increase',
                        () => controller.formatSelection(Attribute.indentL1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextStyleItem(
    BuildContext context,
    String label,
    Attribute attr,
    double size,
    FontWeight weight,
  ) {
    return GestureDetector(
      onTap: () {
        if (attr == Attribute.header) {
          controller.formatSelection(Attribute.header); // reset
        } else {
          controller.formatSelection(attr);
        }
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: AppTheme.liquidGlassDecoration(radius: 16),
        child: Row(
          children: [
            Text(
              label,
              style: AppTheme.bodyLarge(
                color: AppTheme.white,
              ).copyWith(fontSize: size, fontWeight: weight),
            ),
            const Spacer(),
            Icon(
              Icons.check_circle_outline,
              color: AppTheme.white.withOpacity(0.2),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatAction(IconData icon, String label, VoidCallback onTap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassIconButton(onPressed: onTap, icon: icon, size: 24, radius: 20),
        const SizedBox(height: 6),
        Text(label, style: AppTheme.caption(color: AppTheme.greyText)),
      ],
    );
  }
}
