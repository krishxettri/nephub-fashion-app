class HtmlUtils {
  static String decodeEntities(String input) {
    var s = input;
    const named = <String, String>{
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#039;': "'",
      '&apos;': "'",
      '&nbsp;': ' ',
      '&ndash;': '–',
      '&mdash;': '—',
      '&hellip;': '…',
      '&rsquo;': '’',
      '&lsquo;': '‘',
      '&rdquo;': '”',
      '&ldquo;': '“',
      '&#8217;': '’',
      '&#8216;': '‘',
      '&#8220;': '“',
      '&#8221;': '”',
      '&#8211;': '–',
      '&#8212;': '—',
      '&#038;': '&',
    };
    named.forEach((key, value) {
      s = s.replaceAll(key, value);
    });
    s = s.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
      final code = int.tryParse(m.group(1) ?? '');
      return code != null ? String.fromCharCode(code) : m.group(0)!;
    });
    s = s.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
      final code = int.tryParse(m.group(1) ?? '', radix: 16);
      return code != null ? String.fromCharCode(code) : m.group(0)!;
    });
    return s;
  }

  static String stripTags(String html) {
    if (html.isEmpty) return '';
    final withBreaks = html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ');
    final noTags = withBreaks.replaceAll(RegExp(r'<[^>]+>'), '');
    final decoded = decodeEntities(noTags);
    return decoded.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }
}
