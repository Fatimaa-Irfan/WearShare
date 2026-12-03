import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';

/* ============================================================
   CHAT (request conversation)
============================================================ */

class ChatScreen extends StatefulWidget {
  final String requestId;
  final String partnerName;

  const ChatScreen({
    super.key,
    required this.requestId,
    required this.partnerName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final textController = TextEditingController();
  final scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];
  String? myId;
  bool loading = true;
  bool sending = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  void dispose() {
    timer?.cancel();
    textController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> init() async {
    try {
      final me = await ApiService.getMe();
      myId = me['id']?.toString();
    } catch (_) {
      // Without myId, bubbles may show on the wrong side. Messages still load.
    }

    await load();

    // Check for new messages every 5 seconds
    timer = Timer.periodic(const Duration(seconds: 5), (_) => load());
  }

  Future<void> load() async {
    try {
      final list = await ApiService.getMessages(widget.requestId);
      if (!mounted) return;
      setState(() => messages = list);
      _scrollToEnd();
    } catch (e) {
      // Show the error only the first time, not every 5 seconds
      if (mounted && loading) showMessage(ApiService.errorText(e));
    } finally {
      if (mounted && loading) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    final text = textController.text.trim();
    if (text.isEmpty || sending) return;

    setState(() => sending = true);
    try {
      final msg = await ApiService.sendMessage(widget.requestId, text);
      textController.clear();
      if (!mounted) return;
      setState(() => messages = [...messages, msg]);
      _scrollToEnd();
    } catch (e) {
      showMessage(ApiService.errorText(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      }
    });
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Widget _bubble(Map<String, dynamic> m) {
    final mine = m['senderId']?.toString() == myId;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        decoration: BoxDecoration(
          color: mine ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          (m['text'] ?? '').toString(),
          style: TextStyle(
            color: mine ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.partnerName.isEmpty ? 'Chat' : widget.partnerName,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : messages.isEmpty
                  ? const Center(child: Text('No messages yet. Say hello!'))
                  : ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) => _bubble(messages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: sending ? null : send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}