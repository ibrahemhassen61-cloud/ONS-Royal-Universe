import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _gold = Color(0xffffd48a);
const _card = Color(0xff29193a);

class OnsLocalCommunity extends StatefulWidget {
  const OnsLocalCommunity({super.key, this.showEvents = false});
  final bool showEvents;
  @override
  State<OnsLocalCommunity> createState() => _OnsLocalCommunityState();
}

class _OnsLocalCommunityState extends State<OnsLocalCommunity> {
  static const _storageKey = 'ons_demo_community_v1';
  List<({String id, String text, bool liked})> _posts = [];
  Set<String> _savedEvents = {};
  bool _saving = true;
  static const _events = [
    (
      'family',
      'تحدي العائلات',
      Icons.groups_2_outlined,
      'مين يجمع فريقه ويكسب الجولة؟',
    ),
    (
      'support',
      'أوسمة الداعمين',
      Icons.workspace_premium_outlined,
      'توقّع المراكز وشوف شكل قائمة الشرف.',
    ),
    (
      'royal',
      'ليلة القصر',
      Icons.castle_outlined,
      'مجلس وتجارب بصرية في أجواء أُنس الملكية.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  Future<void> _hydrate() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = jsonDecode(p.getString(_storageKey) ?? '{}');
      if (raw is Map && mounted) {
        setState(() {
          if (raw['posts'] is List) {
            _posts = [
              for (final e in raw['posts'])
                if (e is Map && e['id'] is String && e['text'] is String)
                  (
                    id: e['id'] as String,
                    text: e['text'] as String,
                    liked: e['liked'] == true,
                  ),
            ];
          }
          if (raw['savedEvents'] is List) {
            _savedEvents = (raw['savedEvents'] as List)
                .whereType<String>()
                .toSet();
          }
        });
      }
    } on FormatException {
      // A corrupt local demo does not prevent opening the real app.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _persist({
    List<({String id, String text, bool liked})>? posts,
    Set<String>? events,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);
    final nextPosts = posts ?? _posts;
    final nextEvents = events ?? _savedEvents;
    try {
      final p = await SharedPreferences.getInstance();
      final ok = await p.setString(
        _storageKey,
        jsonEncode({
          'posts': [
            for (final post in nextPosts)
              {'id': post.id, 'text': post.text, 'liked': post.liked},
          ],
          'savedEvents': nextEvents.toList()..sort(),
        }),
      );
      if (mounted && ok)
        setState(() {
          _posts = nextPosts;
          _savedEvents = nextEvents;
        });
      if (mounted && !ok)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الحفظ المحلي ما تمش. جرّب تاني.')),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _compose() async {
    var input = '';
    final post = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('منشور تجريبي'),
          content: TextField(
            autofocus: true,
            maxLength: 280,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'اكتب كلمة لأهل أُنس'),
            onChanged: (value) => input = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (input.trim().isNotEmpty)
                  Navigator.of(ctx).pop(input.trim());
              },
              child: const Text('حفظ على الجهاز'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || post == null) return;
    await _persist(
      posts: [
        (
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: post,
          liked: false,
        ),
        ..._posts.take(39),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        initialIndex: widget.showEvents ? 1 : 0,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('مجتمع أُنس'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'المنتدى'),
                Tab(text: 'الفعاليات'),
              ],
            ),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'تجربة محلية • مفيش نشر عام أو تسجيل حضور حقيقي',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _gold, fontSize: 12),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        FilledButton.icon(
                          onPressed: _saving ? null : _compose,
                          icon: const Icon(Icons.edit_note),
                          label: const Text('اكتب منشور'),
                        ),
                        const SizedBox(height: 12),
                        if (_posts.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text(
                              'المنتدى التجريبي فاضي. اكتب أول منشور.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        for (final post in _posts)
                          Card(
                            key: ValueKey('local-post-${post.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(post.text),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        key: ValueKey('local-like-${post.id}'),
                                        tooltip: post.liked
                                            ? 'إلغاء الإعجاب'
                                            : 'إعجاب',
                                        color: _gold,
                                        icon: Icon(
                                          post.liked
                                              ? Icons.favorite
                                              : Icons.favorite_outline,
                                        ),
                                        onPressed: _saving
                                            ? null
                                            : () => _persist(
                                                posts: [
                                                  for (final entry in _posts)
                                                    if (entry.id == post.id)
                                                      (
                                                        id: post.id,
                                                        text: post.text,
                                                        liked: !post.liked,
                                                      )
                                                    else
                                                      entry,
                                                ],
                                              ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        for (final item in _events)
                          Card(
                            child: ListTile(
                              leading: Icon(item.$3, color: _gold),
                              title: Text(item.$2),
                              subtitle: Text(item.$4),
                              trailing: IconButton(
                                key: ValueKey('ons-event-${item.$1}'),
                                color: _gold,
                                tooltip: _savedEvents.contains(item.$1)
                                    ? 'إزالة من المفضلة'
                                    : 'حفظ في المفضلة',
                                icon: Icon(
                                  _savedEvents.contains(item.$1)
                                      ? Icons.bookmark
                                      : Icons.bookmark_outline,
                                ),
                                onPressed: _saving
                                    ? null
                                    : () {
                                        final next = {..._savedEvents};
                                        if (!next.remove(item.$1))
                                          next.add(item.$1);
                                        _persist(events: next);
                                      },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
