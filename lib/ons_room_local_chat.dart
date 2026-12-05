import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// This sandbox never sends messages to a network or impersonates other users.
Future<void> showOnsRoomLocalChat(BuildContext context, String roomId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xff20112d),
    builder: (_) => _RoomLocalChat(roomId: roomId),
  );
}

class _RoomLocalChat extends StatefulWidget {
  const _RoomLocalChat({required this.roomId});
  final String roomId;
  @override
  State<_RoomLocalChat> createState() => _RoomLocalChatState();
}

class _RoomLocalChatState extends State<_RoomLocalChat> {
  final _controller = TextEditingController();
  List<String> _messages = [];
  bool _busy = true;
  String get _storeKey => 'ons_local_chat_v1_${widget.roomId}';
  @override
  void initState() {
    super.initState();
    _loadChat();
  }

  Future<void> _loadChat() async {
    try {
      final store = await SharedPreferences.getInstance();
      if (mounted)
        setState(() => _messages = store.getStringList(_storeKey) ?? []);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add() async {
    final message = _controller.text.trim();
    if (_busy || message.isEmpty) return;
    final history = [..._messages, message];
    final next = history.length > 60
        ? history.sublist(history.length - 60)
        : history;
    setState(() => _busy = true);
    try {
      final store = await SharedPreferences.getInstance();
      final ok = await store.setStringList(_storeKey, next);
      if (!mounted) return;
      if (ok) {
        setState(() => _messages = next);
        _controller.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('مقدرناش نحفظ الرسالة على الجهاز.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.only(bottom: keyboard),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height:
              MediaQuery.sizeOf(context).height * (keyboard > 0 ? .42 : .62),
          child: Column(
            children: [
              const SizedBox(height: 14),
              const Text(
                'دردشة المجلس',
                style: TextStyle(
                  color: Color(0xffffdc9b),
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'تجربة محلية • الرسائل محفوظة على جهازك فقط، ومش بتوصل لحد',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ),
              Expanded(
                child: _messages.isEmpty
                    ? const Center(child: Text('اكتب رسالة تجريبية.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                        reverse: true,
                        itemCount: _messages.length,
                        itemBuilder: (_, i) => Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xff52346e),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(_messages[_messages.length - 1 - i]),
                          ),
                        ),
                      ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          maxLength: 180,
                          maxLines: 1,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _add(),
                          decoration: const InputDecoration(
                            hintText: 'اكتب رسالة',
                            counterText: '',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      IconButton.filled(
                        onPressed: _busy ? null : _add,
                        icon: const Icon(Icons.send_rounded),
                        tooltip: 'حفظ رسالة تجريبية',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
