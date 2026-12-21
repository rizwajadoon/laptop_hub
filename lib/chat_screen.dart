import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'models/laptop.dart';
import 'services/marketplace_logic.dart';
import 'widgets/order_card.dart';

const Color _navy = Color(0xFF173B63);
const Color _teal = Color(0xFF14B8A6);

/// One buyer↔seller conversation about one laptop.
/// Stored in Firestore `chats/{chatId}` with a `messages` subcollection.
class ChatScreen extends StatefulWidget {
  final Laptop laptop;
  final String buyerId;
  final String sellerId;
  final String? buyerEmail;
  final String? sellerEmail;

  const ChatScreen({
    super.key,
    required this.laptop,
    required this.buyerId,
    required this.sellerId,
    this.buyerEmail,
    this.sellerEmail,
  });

  String get chatId => MarketplaceLogic.chatIdFor(
    laptopId: MarketplaceLogic.laptopKey(id: laptop.id, name: laptop.name),
    buyerId: buyerId,
    sellerId: sellerId,
  );

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  bool _sending = false;

  DocumentReference<Map<String, dynamic>> get _chatRef =>
      FirebaseFirestore.instance.collection('chats').doc(widget.chatId);

  String get _myUid => FirebaseAuth.instance.currentUser?.uid ?? '';
  String get _otherEmail {
    final mine = _myUid == widget.buyerId;
    final other = mine ? widget.sellerEmail : widget.buyerEmail;
    return (other == null || other.trim().isEmpty) ? 'Laptop Hub user' : other;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final now = FieldValue.serverTimestamp();
      await _chatRef.set({
        'participants': [widget.buyerId, widget.sellerId],
        'buyerId': widget.buyerId,
        'sellerId': widget.sellerId,
        'buyerEmail': widget.buyerEmail ?? '',
        // Only the buyer writes their own name, so an admin/seller reply
        // never overwrites it. Shown in the Admin Dashboard Chats tab.
        if (_myUid == widget.buyerId)
          'buyerName':
              FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '',
        'sellerEmail': widget.sellerEmail ?? '',
        'laptopId': widget.laptop.id ?? '',
        'laptopName': widget.laptop.name,
        'laptopImage': widget.laptop.image,
        'laptopPrice': widget.laptop.price,
        'lastMessage': text,
        'lastSenderId': _myUid,
        'lastAt': now,
      }, SetOptions(merge: true));
      await _chatRef.collection('messages').add({
        'senderId': _myUid,
        'senderEmail': FirebaseAuth.instance.currentUser?.email ?? '',
        'text': text,
        'createdAt': now,
      });
      _controller.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Message could not be sent. Chat may not be enabled yet: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _timeLabel(dynamic raw) {
    DateTime? date;
    if (raw is Timestamp) date = raw.toDate();
    if (date == null) return '';
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('Chat'),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: _navy,
                  child: Icon(Icons.person_rounded, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _otherEmail,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _navy,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${widget.laptop.name} • ${widget.laptop.price}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _chatRef
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _navy),
                  );
                }
                if (snapshot.hasError) {
                  return _centerMessage(
                    Icons.chat_bubble_outline_rounded,
                    'Chat could not be loaded',
                    'Messages are stored in Firestore. If chat rules are '
                        'not enabled yet, this will work once they are.\n'
                        '${snapshot.error}',
                  );
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return _centerMessage(
                    Icons.chat_bubble_outline_rounded,
                    'No messages yet',
                    'Ask the seller about condition, battery health or '
                        'meeting place. Stay safe: meet in a public place '
                        'and check the laptop before paying.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final mine = data['senderId'] == _myUid;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? _navy : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(mine ? 16 : 4),
                            bottomRight: Radius.circular(mine ? 4 : 16),
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x0D000000), blurRadius: 6),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (data['text'] ?? '').toString(),
                              style: TextStyle(
                                color: mine ? Colors.white : _navy,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _timeLabel(data['createdAt']),
                              style: TextStyle(
                                fontSize: 10,
                                color: mine ? Colors.white70 : Colors.black45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: _teal,
                    child: IconButton(
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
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

  Widget _centerMessage(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// All conversations of the signed-in user, newest activity first.
class ChatsListScreen extends StatelessWidget {
  const ChatsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: laptopHubAppBar('Chats'),
      body: user == null
          ? _empty(
              'Log in to see your chats',
              'Conversations with buyers and sellers will appear here.',
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('chats')
                  .where('participants', arrayContains: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _navy),
                  );
                }
                if (snapshot.hasError) {
                  return _empty(
                    'Could not load chats',
                    'Chat storage may not be enabled yet.\n${snapshot.error}',
                  );
                }
                final docs = [...(snapshot.data?.docs ?? [])]
                  ..sort((a, b) {
                    final at = a.data()['lastAt'];
                    final bt = b.data()['lastAt'];
                    final aDate = at is Timestamp
                        ? at.toDate()
                        : DateTime(2000);
                    final bDate = bt is Timestamp
                        ? bt.toDate()
                        : DateTime(2000);
                    return bDate.compareTo(aDate);
                  });
                if (docs.isEmpty) {
                  return _empty(
                    'No chats yet',
                    'Open a laptop and tap Chat to message the seller.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    final iAmBuyer = data['buyerId'] == user.uid;
                    final otherEmail =
                        (iAmBuyer ? data['sellerEmail'] : data['buyerEmail'])
                            ?.toString();
                    final laptop = Laptop(
                      id: (data['laptopId'] ?? '').toString().isEmpty
                          ? null
                          : data['laptopId'].toString(),
                      userId: data['sellerId']?.toString(),
                      sellerEmail: data['sellerEmail']?.toString(),
                      name: (data['laptopName'] ?? 'Laptop').toString(),
                      specs: '',
                      price: (data['laptopPrice'] ?? '').toString(),
                      image: (data['laptopImage'] ?? 'assets/images/L1.jpg')
                          .toString(),
                      brand: '',
                      ram: '',
                      storage: '',
                      processor: '',
                      condition: '',
                      category: '',
                      description: '',
                    );
                    return Card(
                      color: Colors.white,
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: _navy,
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          (otherEmail == null || otherEmail.isEmpty)
                              ? 'Laptop Hub user'
                              : otherEmail,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _navy,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${laptop.name}\n${(data['lastMessage'] ?? '').toString()}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              laptop: laptop,
                              buyerId: (data['buyerId'] ?? '').toString(),
                              sellerId: (data['sellerId'] ?? '').toString(),
                              buyerEmail: data['buyerEmail']?.toString(),
                              sellerEmail: data['sellerEmail']?.toString(),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _empty(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chat_bubble_outline_rounded,
              size: 56,
              color: Colors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
