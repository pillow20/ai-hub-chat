// Зависимость: flutter_math_fork
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;

class MathMarkdown extends StatelessWidget {
  const MathMarkdown({
    super.key,
    required this.data,
    this.styleSheet,
    this.builders = const {},
    this.onTapLink,
    this.extensionSet,
    this.softLineBreak = false,
    this.selectable = false,
  });

  final String data;
  final MarkdownStyleSheet? styleSheet;
  final Map<String, MarkdownElementBuilder> builders;
  final void Function(String, String?, String)? onTapLink;
  final md.ExtensionSet? extensionSet;
  final bool softLineBreak;
  final bool selectable;

  static final RegExp _display =
      RegExp(r'\\\[(.+?)\\\]|\$\$(.+?)\$\$', dotAll: true);

  @override
  Widget build(BuildContext context) {
    final base = styleSheet?.p ??
        const TextStyle(color: Color(0xFFE4E4E7), fontSize: 15, height: 1.45);

    final segments = <Widget>[];
    int last = 0;

    for (final m in _display.allMatches(data)) {
      if (m.start > last) {
        segments.add(_markdown(data.substring(last, m.start), base));
      }
      final tex = (m.group(1) ?? m.group(2) ?? '').trim();
      if (tex.isNotEmpty) {
        segments.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                tex,
                mathStyle: MathStyle.display,
                textStyle: base.copyWith(fontSize: (base.fontSize ?? 15) + 2),
              ),
            ),
          ),
        );
      }
      last = m.end;
    }

    if (last < data.length) {
      segments.add(_markdown(data.substring(last), base));
    }
    if (segments.isEmpty) {
      segments.add(_markdown(data, base));
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: segments,
    );
    return selectable ? SelectionArea(child: column) : column;
  }

  Widget _markdown(String text, TextStyle base) {
    return MarkdownBody(
      data: text,
      selectable: false,
      extensionSet: extensionSet,
      softLineBreak: softLineBreak,
      onTapLink: onTapLink,
      inlineSyntaxes: [MathInlineSyntax()],
      builders: {
        ...builders,
        'math': MathElementBuilder(base: base),
      },
      styleSheet: styleSheet,
    );
  }
}

class MathInlineSyntax extends md.InlineSyntax {
  MathInlineSyntax() : super(r'\\\((.+?)\\\)|\$([^\$\n]+?)\$');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final tex = match.group(1) ?? match.group(2) ?? '';
    parser.addNode(md.Element('math', [md.Text(tex)]));
    return true;
  }
}

class MathElementBuilder extends MarkdownElementBuilder {
  MathElementBuilder({required this.base});
  final TextStyle base;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final tex = element.textContent.trim();
    if (tex.isEmpty) return const SizedBox.shrink();
    final style = (parentStyle ?? base);
    return Math.tex(
      tex,
      mathStyle: MathStyle.text,
      textStyle: style.copyWith(color: style.color ?? base.color),
    );
  }
}
