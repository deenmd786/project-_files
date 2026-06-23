import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;

import '../../config/constants.dart';

class RichTextEditor extends StatefulWidget {
  final String content;
  final Function(String) onChanged;
  
  const RichTextEditor({
    super.key,
    required this.content,
    required this.onChanged,
  });
  
  @override
  State<RichTextEditor> createState() => RichTextEditorState();
}

class RichTextEditorState extends State<RichTextEditor> {
  late quill.QuillController _controller;
  late FocusNode _focusNode; 
  
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    
    if (widget.content.isNotEmpty) {
      try {
        final decoded = jsonDecode(widget.content);
        final doc = quill.Document.fromJson(decoded);
        _controller = quill.QuillController(
          document: doc,
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (e) {
        final doc = quill.Document()..insert(0, widget.content);
        _controller = quill.QuillController(
          document: doc,
          selection: const TextSelection.collapsed(offset: 0),
        );
      }
    } else {
      _controller = quill.QuillController.basic();
    }
    
    _controller.addListener(_onTextChanged);
  }
  
  void _onTextChanged() {
    final jsonStr = jsonEncode(_controller.document.toDelta().toJson());
    widget.onChanged(jsonStr);
  }
  
  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // 1. Editor
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: quill.QuillEditor.basic(
              controller: _controller,
              focusNode: _focusNode,
            ),
          ),
        ),
        
        // 2. Toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(isDark ? 0.3 : 0.5),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(AppConstants.cardRadius),
              bottomRight: Radius.circular(AppConstants.cardRadius),
            ),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).dividerColor.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: quill.QuillSimpleToolbar(
            controller: _controller,
            config: const quill.QuillSimpleToolbarConfig(
              // FIX: Explicit iconTheme block removed to prevent parameter assignment mismatches.
              // The toolbar icons will naturally inherit active states from Theme.of(context).
              showColorButton: true,
              showBackgroundColorButton: true,
              showSearchButton: true,
              showSubscript: true,
              showSuperscript: true,
              
              // Disabled Unnecessary Clutter
              showFontFamily: false,
              showFontSize: false,
              showStrikeThrough: false,
              showInlineCode: false,
              showClearFormat: false,
              showAlignmentButtons: false,
              showListCheck: false,
              showCodeBlock: false,
              showIndent: false,
              showDirection: false,
              
              // Standard Formatting
              showHeaderStyle: true, 
              showUndo: true,
              showRedo: true,
              showListNumbers: true,
              showListBullets: true,
              showQuote: true,
              showLink: true, 
            ),
          ),
        ),
      ],
    );
  }
}