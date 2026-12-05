import 'package:flutter/material.dart';

/// An in-memory, synthetic data playground. This is not an authenticated
/// admin surface and must never be used to authorize an action.
class OnsRoyalAdminPreview extends StatefulWidget {
  const OnsRoyalAdminPreview({super.key});

  @override
  State<OnsRoyalAdminPreview> createState() => _OnsRoyalAdminPreviewState();
}

enum _Section {
  overview('نظرة عامة', Icons.space_dashboard_outlined),
  users('المستخدمون', Icons.group_outlined),
  rooms('الرومات', Icons.graphic_eq_rounded),
  reports('البلاغات', Icons.flag_outlined),
  gifts('الهدايا', Icons.card_giftcard_rounded),
  stores('VIP والنبيل', Icons.workspace_premium_outlined),
  audit('سجلّ المراجعة', Icons.manage_history_rounded);

  const _Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _Entry {
  _Entry(
    this.id,
    this.name,
    this.detail, {
    this.active = true,
    this.price,
    this.stock,
  });
  final String id;
  final String name;
  String detail;
  bool active;
  int? price;
  int? stock;
}

class _OnsRoyalAdminPreviewState extends State<OnsRoyalAdminPreview> {
  static const _bg = Color(0xFF0D0715);
  static const _panel = Color(0xFF1B1028);
  static const _gold = Color(0xFFFFD88A);
  static const _muted = Color(0xFFC2AECF);
  static const _purple = Color(0xFF9B69DE);

  final Map<_Section, List<_Entry>> _data = {
    _Section.users: [
      _Entry('1500000', 'ضيف الأُنس', 'عضو'),
      _Entry('1500001', 'زهرة الليل', 'عضو'),
      _Entry('1', 'مشرف تجريبي', 'مشرف'),
      _Entry('1500002', 'نجم المجلس', 'عضو', active: false),
    ],
    _Section.rooms: [
      _Entry('R01', 'الصالون الملكي', 'مجلس عام'),
      _Entry('R02', 'ليالي أُنس', 'مجلس عام'),
      _Entry('R03', 'مجلس الأصدقاء', 'مجلس خاص', active: false),
    ],
    _Section.reports: [
      _Entry('B01', 'اسم مجلس غير مناسب', 'الصالون الملكي'),
      _Entry('B02', 'رسالة مزعجة', 'ليالي أُنس'),
      _Entry('B03', 'إعلان مكرّر', 'مجلس الأصدقاء', active: false),
    ],
    _Section.gifts: [
      _Entry('G01', 'وردة أُنس', 'هدية عامة', price: 10, stock: 100),
      _Entry('G02', 'تاج الليل', 'هدية مميزة', price: 8500, stock: 28),
      _Entry('G03', 'قلعة التنين', 'هدية أسطورية', price: 5000000, stock: 5),
    ],
    _Section.stores: [
      _Entry('VIP', 'أرقام VIP', '100 رقم مميز · 30 يومًا'),
      _Entry('NOBLE', 'أرقام النبيل', '10 أرقام متكررة · تبدأ بـ 0000000'),
    ],
  };

  final List<(String, String)> _audit = [
    ('لوحة التحكم', 'تم تحميل بيانات اختبار مصطنعة، بلا اتصال بالخادم.'),
  ];
  final _search = TextEditingController();
  _Section _section = _Section.overview;
  bool _onlyActive = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _switch(_Section section) {
    setState(() {
      _section = section;
      _onlyActive = false;
      _search.clear();
    });
  }

  bool _match(String s) =>
      s.toLowerCase().contains(_search.text.trim().toLowerCase());

  void _record(_Section section, String note) =>
      _audit.insert(0, (section.label, note));

  String _status(_Section section, _Entry item) => switch (section) {
    _Section.users => item.active ? 'نشط' : 'موقوف تجريبيًا',
    _Section.rooms => item.active ? 'ظاهر' : 'مخفي',
    _Section.reports => item.active ? 'قيد المراجعة' : 'تمت المعالجة',
    _Section.gifts || _Section.stores => item.active ? 'ظاهر' : 'مخفي',
    _ => '',
  };

  String _action(_Section section, _Entry item) => switch (section) {
    _Section.users => item.active ? 'إيقاف تجريبي' : 'استعادة تجريبية',
    _Section.reports => item.active ? 'معالجة البلاغ' : 'إعادة فتح البلاغ',
    _ => item.active ? 'إخفاء تجريبي' : 'إظهار تجريبي',
  };

  Future<void> _toggle(_Entry item) async {
    final section = _section;
    final action = _action(section, item);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: _panel,
        title: Text(action),
        content: Text(
          'هل تريد تطبيق الإجراء على «${item.name}»؟ التغيير محلي ولن يؤثر على التطبيق الحقيقي.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            key: const ValueKey('ons-admin-confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('تأكيد التجربة'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      item.active = !item.active;
      _record(section, '$action: ${item.name}');
    });
  }

  Future<void> _changeRole(_Entry item) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialog) => SimpleDialog(
        backgroundColor: _panel,
        title: const Text('دور في المعاينة فقط'),
        children: [
          for (final role in ['عضو', 'مشرف', 'مدير'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, role),
              child: Text(role),
            ),
        ],
      ),
    );
    if (!mounted || selected == null || selected == item.detail) return;
    setState(() {
      item.detail = selected;
      _record(
        _Section.users,
        'تغيير الدور في المعاينة: ${item.name} ← $selected',
      );
    });
  }

  Future<void> _editGift(_Entry item) async {
    final result = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _GiftEditDialog(
        name: item.name,
        price: item.price!,
        stock: item.stock!,
        color: _panel,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      item.price = result.$1;
      item.stock = result.$2;
      _record(_Section.gifts, 'تعديل السعر والمخزون في المعاينة: ${item.name}');
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _gold,
        title: const Text('لوحة تحكم أُنس'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _hero(),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  for (final section in _Section.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 7),
                      child: ChoiceChip(
                        key: ValueKey('ons-admin-${section.name}'),
                        showCheckmark: false,
                        avatar: Icon(
                          section.icon,
                          size: 16,
                          color: section == _section ? _gold : _muted,
                        ),
                        label: Text(section.label),
                        labelStyle: TextStyle(
                          color: section == _section ? _gold : _muted,
                        ),
                        selectedColor: const Color(0xFF38234F),
                        backgroundColor: _panel,
                        side: BorderSide(
                          color: section == _section
                              ? _gold.withValues(alpha: .6)
                              : _purple.withValues(alpha: .24),
                        ),
                        selected: _section == section,
                        onSelected: (_) => _switch(section),
                      ),
                    ),
                ],
              ),
            ),
            if (_section != _Section.overview) _toolbar(),
            Expanded(
              child: ListView(
                key: ValueKey('ons-admin-section-${_section.name}'),
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 26),
                children: _section == _Section.overview
                    ? _overview()
                    : _section == _Section.audit
                    ? _auditList()
                    : _entries(),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _hero() => Container(
    margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF452565), Color(0xFF211333), Color(0xFF130B1D)],
      ),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _gold.withValues(alpha: .36)),
    ),
    child: const Row(
      children: [
        Icon(Icons.admin_panel_settings_outlined, color: _gold, size: 34),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إدارة العالم الملكي',
                style: TextStyle(
                  color: _gold,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'بيانات وهمية · إجراءات محلية لا تؤثر على الحسابات',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _toolbar() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 5, 14, 2),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('ons-admin-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'ابحث بالاسم أو الرقم',
            hintStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(Icons.search, color: _gold),
            filled: true,
            fillColor: _panel,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        if (_section != _Section.audit)
          FilterChip(
            key: const ValueKey('ons-admin-filter'),
            label: Text(
              _section == _Section.reports
                  ? 'البلاغات المفتوحة فقط'
                  : 'العناصر النشطة فقط',
            ),
            selected: _onlyActive,
            onSelected: (on) => setState(() => _onlyActive = on),
          ),
      ],
    ),
  );

  List<Widget> _overview() => [
    const Text(
      'أرقام المعاينة',
      style: TextStyle(color: _gold, fontSize: 18, fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 10),
    LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - 9) / 2;
        return Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final section in [
              _Section.users,
              _Section.rooms,
              _Section.reports,
              _Section.gifts,
            ])
              SizedBox(
                width: half,
                child: _card(
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _switch(section),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Icon(section.icon, color: _purple, size: 20),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_data[section]!.where((e) => e.active).length}',
                                  style: const TextStyle(
                                    color: _gold,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  section.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
    const SizedBox(height: 18),
    _card(
      ListTile(
        leading: const Icon(Icons.manage_history, color: _gold),
        title: const Text('سجلّ المراجعة'),
        subtitle: Text(
          '${_audit.length} عملية في الجلسة التجريبية',
          style: const TextStyle(color: _muted),
        ),
        onTap: () => _switch(_Section.audit),
      ),
    ),
    const SizedBox(height: 9),
    _card(
      const ListTile(
        leading: Icon(Icons.verified_user_outlined, color: _gold),
        title: Text('الصلاحيات الحقيقية غير مفعّلة'),
        subtitle: Text(
          'عرض الأدوار وتعديلها محليًا فقط. لوحة الإدارة المنشورة تحتاج توثيق خادم.',
          style: TextStyle(color: _muted),
        ),
      ),
    ),
  ];

  List<Widget> _entries() {
    final list = _data[_section]!
        .where(
          (e) =>
              (!_onlyActive || e.active) &&
              _match('${e.id} ${e.name} ${e.detail}'),
        )
        .toList();
    if (list.isEmpty) return [_empty()];
    return [
      for (final item in list) ...[_entry(item), const SizedBox(height: 8)],
    ];
  }

  Widget _entry(_Entry item) => _card(
    Padding(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_section.icon, color: _gold, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${item.id} · ${item.detail}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  _status(_section, item),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: item.active ? _gold : _muted,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          if (item.price != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${item.price} ماسة · المخزون التجريبي: ${item.stock}',
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                key: ValueKey('ons-admin-toggle-${item.id}'),
                onPressed: () => _toggle(item),
                child: Text(_action(_section, item)),
              ),
              if (_section == _Section.users)
                TextButton(
                  onPressed: () => _changeRole(item),
                  child: const Text('تغيير الدور'),
                ),
              if (_section == _Section.gifts)
                TextButton(
                  onPressed: () => _editGift(item),
                  child: const Text('السعر والمخزون'),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _auditList() {
    final rows = _audit.where((e) => _match('${e.$1} ${e.$2}')).toList();
    if (rows.isEmpty) return [_empty()];
    return [
      for (final row in rows) ...[
        _card(
          ListTile(
            leading: const Icon(Icons.history, color: _gold),
            title: Text(row.$2, style: const TextStyle(color: Colors.white)),
            subtitle: Text(row.$1, style: const TextStyle(color: _muted)),
          ),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  Widget _card(Widget child) => Material(
    color: _panel,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: _purple.withValues(alpha: .27)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  Widget _empty() => const Padding(
    padding: EdgeInsets.all(14),
    child: Text('مفيش نتائج مطابقة.', style: TextStyle(color: _muted)),
  );
}

class _GiftEditDialog extends StatefulWidget {
  const _GiftEditDialog({
    required this.name,
    required this.price,
    required this.stock,
    required this.color,
  });

  final String name;
  final int price;
  final int stock;
  final Color color;

  @override
  State<_GiftEditDialog> createState() => _GiftEditDialogState();
}

class _GiftEditDialogState extends State<_GiftEditDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _price = TextEditingController(
    text: '${widget.price}',
  );
  late final TextEditingController _stock = TextEditingController(
    text: '${widget.stock}',
  );

  @override
  void dispose() {
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _range(String? text, int min, int max) {
    final value = int.tryParse(text?.trim() ?? '');
    return value != null && value >= min && value <= max
        ? null
        : 'أدخل رقمًا بين $min و$max';
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: widget.color,
    title: Text(widget.name),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'السعر بالماس'),
              validator: (text) => _range(text, 10, 5000000),
            ),
            TextFormField(
              controller: _stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'المخزون التجريبي'),
              validator: (text) => _range(text, 0, 999999),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState?.validate() != true) return;
          Navigator.pop(context, (
            int.parse(_price.text.trim()),
            int.parse(_stock.text.trim()),
          ));
        },
        child: const Text('حفظ في المعاينة'),
      ),
    ],
  );
}
