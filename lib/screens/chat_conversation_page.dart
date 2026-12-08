import 'package:flutter/material.dart';
import '../main.dart';
import '../models/chat_conversation.dart';
import '../services/chat_service.dart';
import '../services/moderation_service.dart';
import '../services/message_guard.dart';
import '../services/offer_service.dart';
import '../config/fees.dart';
import '../widgets/report_dialog.dart';

class ChatConversationPage extends StatefulWidget {
  final String conversationId;
  final String title;

  const ChatConversationPage({super.key, required this.conversationId, required this.title});

  @override
  State<ChatConversationPage> createState() => _ChatConversationPageState();
}

class _ChatConversationPageState extends State<ChatConversationPage> {
  final _controller = TextEditingController();
  late Future<List<ChatMessage>> _future;
  final _scrollController = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ChatService.getMessages(widget.conversationId);
  }

  Future<void> _blockOtherUser() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bloquer cet utilisateur ?'),
        content: const Text(
          'Vous ne verrez plus cette conversation et cette personne ne pourra plus vous notifier.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bloquer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    final otherId = await ChatService.getOtherParticipantId(widget.conversationId);
    if (otherId == null) return;
    await ModerationService.blockUser(otherId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Utilisateur bloqué.')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    if (MessageGuard.isBlocked(text)) {
      _showBlocked();
      return;
    }
    setState(() => _sending = true);
    _controller.clear();
    try {
      await ChatService.sendMessage(widget.conversationId, text);
      setState(_load);
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } on BlockedMessageException {
      _controller.text = text;
      _showBlocked();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showBlocked() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.shield_outlined, color: Color(0xFF102D55)),
        title: const Text('Message non envoyé'),
        content: const Text(MessageGuard.warning),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Compris'))],
      ),
    );
  }

  Widget _offersPanel() {
    final myId = supabase.auth.currentUser?.id;
    return FutureBuilder<List<Offer>>(
      future: OfferService.forConversation(widget.conversationId),
      builder: (context, snap) {
        final offers = (snap.data ?? []).where((o) => o.status == 'pending' || o.status == 'accepted').take(3).toList();
        if (offers.isEmpty) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: const Color(0xFFFFF8E6),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final o in offers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Offre ${Fees.money(o.amount)} · ${o.productName ?? ''} · ${o.status == 'accepted' ? 'acceptée' : 'en attente'}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      if (o.status == 'pending' && o.buyerId != myId) ...[
                        TextButton(
                          onPressed: () async {
                            await OfferService.respond(o, widget.conversationId, false);
                            if (mounted) setState(_load);
                          },
                          child: const Text('Refuser', style: TextStyle(color: Colors.red)),
                        ),
                        FilledButton(
                          onPressed: () async {
                            await OfferService.respond(o, widget.conversationId, true);
                            if (mounted) setState(_load);
                          },
                          child: const Text('Accepter'),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final myId = supabase.auth.currentUser?.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'report') {
                await showReportDialog(context, itemType: 'user', itemId: widget.conversationId);
              } else if (value == 'block') {
                await _blockOtherUser();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'report', child: Text('Signaler cette conversation')),
              PopupMenuItem(value: 'block', child: Text('Bloquer cet utilisateur')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _offersPanel(),
          Expanded(
            child: FutureBuilder<List<ChatMessage>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) {
                  return const Center(
                    child: Text('Aucun message. Dis bonjour !', style: TextStyle(color: Colors.black54)),
                  );
                }
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
                  }
                });
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final m = messages[i];
                    final isMine = m.senderId == myId;
                    return Align(
                      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMine ? const Color(0xFF102D55) : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          m.content,
                          style: TextStyle(color: isMine ? Colors.white : Colors.black87, fontSize: 14),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Écris un message...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF102D55),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _sending ? null : _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
