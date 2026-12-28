import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../config/app_theme.dart';
import '../providers/locale_provider.dart';
import '../services/external_actions.dart';
import '../services/html_utils.dart';
import '../widgets/empty_state.dart';

class _ContentBlock {
  final String type; // 'h1' | 'h2' | 'li' | 'p'
  final String text;
  const _ContentBlock(this.type, this.text);
}

class PolicyReaderScreen extends StatefulWidget {
  final String title;
  final String slug;
  final String fallbackUrl;

  const PolicyReaderScreen({
    super.key,
    required this.title,
    required this.slug,
    required this.fallbackUrl,
  });

  @override
  State<PolicyReaderScreen> createState() => _PolicyReaderScreenState();
}

class _PolicyReaderScreenState extends State<PolicyReaderScreen> {
  bool _loading = true;
  String? _error;
  String? _modifiedDate;
  List<_ContentBlock> _blocks = const [];

  @override
  void initState() {
    super.initState();
    _fetchPage();
  }

  Future<void> _fetchPage() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse(
        '${AppConfig.wpApiBase}/pages?slug=${Uri.encodeComponent(widget.slug)}&_fields=title,content,modified',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 20));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('Could not load page (${res.statusCode}).');
      }
      final decoded = jsonDecode(res.body);
      if (decoded is! List || decoded.isEmpty) {
        throw Exception('Page content not found.');
      }
      final page = decoded.first as Map<String, dynamic>;
      final contentMap = (page['content'] as Map<String, dynamic>?) ?? const {};
      final rawHtml = (contentMap['rendered'] as String?) ?? '';
      final modifiedRaw = (page['modified'] as String?) ?? '';

      setState(() {
        _modifiedDate = modifiedRaw.length >= 10
            ? modifiedRaw.substring(0, 10)
            : null;
        _blocks = _parseHtmlBlocks(rawHtml);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  static List<_ContentBlock> _parseHtmlBlocks(String html) {
    final cleaned = html
        .replaceAll(
          RegExp(r'<script[^>]*>[\s\S]*?</script>', caseSensitive: false),
          '',
        )
        .replaceAll(
          RegExp(r'<style[^>]*>[\s\S]*?</style>', caseSensitive: false),
          '',
        );

    final pattern = RegExp(
      r'<(h1|h2|h3|h4|li|p)(?:\s[^>]*)?>([\s\S]*?)</\1>',
      caseSensitive: false,
    );

    final blocks = <_ContentBlock>[];
    for (final match in pattern.allMatches(cleaned)) {
      final tag = (match.group(1) ?? 'p').toLowerCase();
      var text = HtmlUtils.stripTags(match.group(2) ?? '')
          .replaceAll('\u00A0', ' ')
          .replaceAll('\uE002', ' ')
          .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
          .trim();
      if (text.isEmpty || text == '•') continue;
      // Avoid duplicating nested p inside li or empty headings
      if (tag == 'h1') {
        blocks.add(_ContentBlock('h1', text));
      } else if (tag == 'h2' || tag == 'h3' || tag == 'h4') {
        blocks.add(_ContentBlock('h2', text));
      } else if (tag == 'li') {
        blocks.add(_ContentBlock('li', text));
      } else {
        blocks.add(_ContentBlock('p', text));
      }
    }

    if (blocks.isEmpty) {
      final fallback = HtmlUtils.stripTags(cleaned).trim();
      if (fallback.isNotEmpty) {
        blocks.add(_ContentBlock('p', fallback));
      }
    }
    return blocks;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LocaleProvider>().strings;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Open in Browser',
            icon: const Icon(Icons.open_in_new, size: 20),
            onPressed: () => ExternalActions.openUrl(widget.fallbackUrl),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.goldDark),
            )
          : _error != null
              ? EmptyStateView(
                  icon: Icons.description_outlined,
                  title: widget.title,
                  subtitle: _error!,
                  actionLabel: s.retry,
                  onAction: _fetchPage,
                )
              : RefreshIndicator(
                  color: AppColors.goldDark,
                  onRefresh: _fetchPage,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_modifiedDate != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldSoft,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${s.lastUpdated}: $_modifiedDate',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldDark,
                                    ),
                                  ),
                                ),
                              ),
                            ..._blocks.map((b) {
                              switch (b.type) {
                                case 'h1':
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: 4,
                                      bottom: 10,
                                    ),
                                    child: Text(
                                      b.text,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                        height: 1.25,
                                      ),
                                    ),
                                  );
                                case 'h2':
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: 18,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      b.text,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.charcoal,
                                        height: 1.3,
                                      ),
                                    ),
                                  );
                                case 'li':
                                  return Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 6,
                                      bottom: 6,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 7),
                                          child: CircleAvatar(
                                            radius: 3,
                                            backgroundColor: AppColors.goldDark,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            b.text,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppColors.textSecondary,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                default:
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Text(
                                      b.text,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                        height: 1.55,
                                      ),
                                    ),
                                  );
                              }
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
