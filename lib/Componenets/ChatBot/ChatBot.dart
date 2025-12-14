import "dart:convert";
import "package:flutter/material.dart";
import "package:flutter/services.dart" show rootBundle;

import "../Home/Care.dart";

 // ✅ update this import to your CarePage path

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatMessage {
  _ChatMessage({
    required this.text,
    required this.fromBot,
    this.isTyping = false,
    this.time = "",
    this.suggestTab, // 0 doctor, 1 counselor
    this.suggestTitle,
    this.suggestSubtitle,
  });

  final String text;
  final bool fromBot;
  final bool isTyping;
  final String time;

  final int? suggestTab;
  final String? suggestTitle;
  final String? suggestSubtitle;
}

class _KbEntry {
  final String id;
  final String category;
  final String name;
  final List<String> symptomsExamples;
  final String description;
  final String whenToSeekHelp;
  final String recommendedProfessional;
  final String severityLevel;

  _KbEntry({
    required this.id,
    required this.category,
    required this.name,
    required this.symptomsExamples,
    required this.description,
    required this.whenToSeekHelp,
    required this.recommendedProfessional,
    required this.severityLevel,
  });

  factory _KbEntry.fromJson(Map<String, dynamic> json) {
    List<String> listToStrings(dynamic v) {
      if (v is List) return v.map((e) => e.toString()).toList();
      return <String>[];
    }

    return _KbEntry(
      id: (json["id"] ?? "").toString(),
      category: (json["category"] ?? "").toString(),
      name: (json["name"] ?? "").toString(),
      symptomsExamples: listToStrings(json["symptoms_examples"]),
      description: (json["description"] ?? "").toString(),
      whenToSeekHelp: (json["when_to_seek_help"] ?? "").toString(),
      recommendedProfessional:
      (json["recommended_professional"] ?? "").toString(),
      severityLevel: (json["severity_level"] ?? "").toString(),
    );
  }
}

class _ChatBotPageState extends State<ChatBotPage> {
  static const List<String> _quickPrompts = <String>[
    "I have headache and stress",
    "I feel anxious and can't sleep",
    "I have fever and body aches",
    "I have stomach pain and nausea",
    "I feel sad and low motivation",
  ];

  final List<_ChatMessage> _messages = <_ChatMessage>[];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  List<_KbEntry> _kb = <_KbEntry>[];
  bool _kbLoading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    _messages.clear();
    _addBot(
      "Hi 👋 I’m Nutrio Assistant.\n"
          "Tell me your symptoms and I’ll suggest what kind of help you may need.\n\n"
          "This is guidance only — not a medical diagnosis.",
    );

    await _loadKb();
    if (!mounted) return;

    if (_kb.isNotEmpty) {
      _addBot("✅ Ready. Example: “Fever and body pain for 2 days.”");
    } else {
      _addBot(
        "⚠️ I couldn’t load the health knowledge file.\n"
            "Check pubspec assets and run: flutter pub get",
      );
    }
  }

  Future<void> _loadKb() async {
    setState(() => _kbLoading = true);

    try {
      final raw = await rootBundle.loadString("assets/health_kb.json");
      final decoded = jsonDecode(raw);

      final List<_KbEntry> entries = <_KbEntry>[];
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            entries.add(_KbEntry.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
      _kb = entries;
    } catch (_) {
      _kb = <_KbEntry>[];
    } finally {
      if (mounted) setState(() => _kbLoading = false);
    }
  }

  String _nowTime() {
    final t = TimeOfDay.now();
    final hh = t.hour.toString().padLeft(2, "0");
    final mm = t.minute.toString().padLeft(2, "0");
    return "$hh:$mm";
  }

  void _addBot(String text) {
    setState(() {
      _messages.add(
        _ChatMessage(text: text, fromBot: true, time: _nowTime()),
      );
    });
    _scrollToBottom();
  }

  void _addBotSuggestion({
    required String title,
    required String subtitle,
    required int tab,
  }) {
    setState(() {
      _messages.add(
        _ChatMessage(
          text: "",
          fromBot: true,
          time: _nowTime(),
          suggestTab: tab,
          suggestTitle: title,
          suggestSubtitle: subtitle,
        ),
      );
    });
    _scrollToBottom();
  }

  void _addUser(String text) {
    setState(() {
      _messages.add(
        _ChatMessage(text: text, fromBot: false, time: _nowTime()),
      );
    });
    _scrollToBottom();
  }

  void _addTyping() {
    setState(() {
      _messages.add(_ChatMessage(text: "", fromBot: true, isTyping: true));
    });
    _scrollToBottom();
  }

  void _removeTyping() {
    setState(() => _messages.removeWhere((m) => m.isTyping));
  }

  Future<void> _scrollToBottom() async {
    await Future.delayed(const Duration(milliseconds: 20));
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  // -------- matching ----------
  static final RegExp _tokenRx = RegExp(r"[a-zA-Z]+");

  Set<String> _tokens(String s) {
    return _tokenRx
        .allMatches(s.toLowerCase())
        .map((m) => m.group(0))
        .whereType<String>()
        .where((t) => t.length >= 3)
        .toSet();
  }

  int _score(_KbEntry e, Set<String> input) {
    if (input.isEmpty) return 0;
    final pool = <String>{};

    pool.addAll(_tokens(e.name));
    for (final ex in e.symptomsExamples) {
      pool.addAll(_tokens(ex));
    }

    int score = 0;
    for (final t in input) {
      if (pool.contains(t)) score += 3;
    }
    return score;
  }

  List<_KbEntry> _topMatches(String userText) {
    final input = _tokens(userText);
    final scored = _kb
        .map((e) => MapEntry(e, _score(e, input)))
        .where((p) => p.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return scored.take(3).map((e) => e.key).toList();
  }

  bool _isEmergency(_KbEntry e) {
    final sev = e.severityLevel.toLowerCase();
    final id = e.id.toLowerCase();
    return sev.contains("critical") ||
        id.contains("self_harm") ||
        id.contains("suicid");
  }

  int _suggestTabFromProfessional(String pro) {
    final p = pro.toLowerCase();
    // If contains "doctor" -> Doctor tab
    if (p.contains("doctor")) return 0;
    // Otherwise -> Counselor tab
    return 1;
  }

  String _suggestTitle(int tab) =>
      tab == 0 ? "Consult with a Doctor" : "Consult with a Counselor";

  String _suggestSubtitle(int tab) => tab == 0
      ? "See available doctors and specialists based on your symptoms."
      : "See available counselors for support and guidance.";

  // -------- send ----------
  Future<void> _send([String? preset]) async {
    if (_busy == true) return;

    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;

    FocusScope.of(context).unfocus();
    _input.clear();
    _addUser(text);

    if (_kbLoading == true) {
      _addBot("Loading health knowledge…");
      return;
    }
    if (_kb.isEmpty) {
      _addBot("Knowledge is not available. Please check assets and pubspec.");
      return;
    }

    setState(() => _busy = true);
    _addTyping();
    await Future.delayed(const Duration(milliseconds: 520));
    _removeTyping();

    final matches = _topMatches(text);

    if (matches.isEmpty) {
      _addBot(
        "I couldn’t find a close match.\n\n"
            "Try writing more details like duration + severity.\n"
            "Example: “headache and dizziness for 3 days”",
      );
      setState(() => _busy = false);
      return;
    }

    final top = matches.first;

    if (_isEmergency(top)) {
      _addBot(
        "⚠️ This may be serious.\n\n"
            "If you feel unsafe or symptoms are severe, contact emergency services immediately.",
      );
      setState(() => _busy = false);
      return;
    }

    final sb = StringBuffer()
      ..writeln("Here are the closest matches:")
      ..writeln("");

    for (final m in matches) {
      sb.writeln("• ${m.name}");
      if (m.description.trim().isNotEmpty) sb.writeln("  ${m.description.trim()}");
      if (m.whenToSeekHelp.trim().isNotEmpty) {
        sb.writeln("  ✅ When to seek help: ${m.whenToSeekHelp.trim()}");
      }
      sb.writeln("");
    }

    _addBot(sb.toString().trim());

    // ✅ Suggest care CTA based on recommended_professional
    final tab = _suggestTabFromProfessional(top.recommendedProfessional);
    _addBotSuggestion(
      title: _suggestTitle(tab),
      subtitle: _suggestSubtitle(tab),
      tab: tab,
    );

    setState(() => _busy = false);
  }

  // -------- UI ----------
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final headerTitle = _kbLoading
        ? "Loading…"
        : (_kb.isNotEmpty ? "Ask about symptoms" : "Knowledge not loaded");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nutrio Assistant"),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Restart",
            onPressed: _start,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: cs.primaryContainer.withOpacity(0.55),
                border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: cs.primaryContainer,
                    ),
                    child: const Icon(Icons.health_and_safety_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      headerTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                  ),
                  if (_kbLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];

                if (m.isTyping) return const _TypingBubblePremium();

                // ✅ suggestion card message
                if (m.suggestTab != null) {
                  return _CareSuggestionCard(
                    title: m.suggestTitle ?? "Consultation",
                    subtitle: m.suggestSubtitle ?? "",
                    buttonText: "Get consultant now",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CarePage(initialTab: m.suggestTab!),
                        ),
                      );
                    },
                  );
                }

                return _ChatBubblePremium(
                  text: m.text,
                  fromBot: m.fromBot,
                  time: m.time,
                );
              },
            ),
          ),

          if (_busy == false && _quickPrompts.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                itemBuilder: (_, i) => _PromptChip(
                  label: _quickPrompts[i],
                  onTap: () => _send(_quickPrompts[i]),
                ),
                separatorBuilder: (_, __) => const SizedBox(width: 10),
              ),
            ),

          const SizedBox(height: 8),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
                  boxShadow: [
                    BoxShadow(
                      color: cs.shadow.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        enabled: _busy != true,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: "Type symptoms…",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _busy == true ? null : () => _send(),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      child: const Icon(Icons.send_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- UI widgets ----------------

class _PromptChip extends StatelessWidget {
  const _PromptChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surfaceVariant.withOpacity(0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ChatBubblePremium extends StatelessWidget {
  const _ChatBubblePremium({
    required this.text,
    required this.fromBot,
    required this.time,
  });

  final String text;
  final bool fromBot;
  final String time;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final align = fromBot ? Alignment.centerLeft : Alignment.centerRight;
    final bg = fromBot ? cs.surfaceVariant : cs.primaryContainer;
    final fg = fromBot ? cs.onSurfaceVariant : cs.onPrimaryContainer;

    final radius = BorderRadius.only(
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(fromBot ? 6 : 18),
      bottomRight: Radius.circular(fromBot ? 18 : 6),
    );

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: cs.outlineVariant.withOpacity(0.35)),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
            fromBot ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              Text(text, style: TextStyle(color: fg, height: 1.25)),
              const SizedBox(height: 6),
              Text(
                time,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg.withOpacity(0.7),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubblePremium extends StatelessWidget {
  const _TypingBubblePremium();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cs.outlineVariant.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            _Dot(),
            SizedBox(width: 4),
            _Dot(delay: 120),
            SizedBox(width: 4),
            _Dot(delay: 240),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({this.delay = 0});
  final int delay;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _c.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return FadeTransition(
      opacity: Tween<double>(begin: 0.25, end: 1).animate(_c),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: cs.onSurfaceVariant,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

class _CareSuggestionCard extends StatelessWidget {
  const _CareSuggestionCard({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.open_in_new_rounded, size: 18),
                      const SizedBox(width: 8),
                      Text(buttonText),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
