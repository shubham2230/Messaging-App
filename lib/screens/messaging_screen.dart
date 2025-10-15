import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:vartalap/shared/const.dart';

class MessagingScreen extends StatefulWidget {
  static const id = 'messaging_screen';

  final String friendId;
  final String friendName;
  final String? friendProfilePic;

  const MessagingScreen({
    super.key,
    required this.friendId,
    required this.friendName,
    required this.friendProfilePic
  });



  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late String _chatId;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    final currentUid = _auth.currentUser!.uid;
    final friendUid = widget.friendId;

    //Ensure a consistent chatId for both users
    _chatId = currentUid.hashCode <= friendUid.hashCode
    ? '${currentUid}_$friendUid'
        :'${friendUid}_$currentUid';
  }

  //send message to firestore
  Future<void> _sendMessage(String text) async{
    if(text.trim().isEmpty)return;
    final user = _auth.currentUser!;
    await _firestore.collection('chats').doc(_chatId).collection('messages').add({
      'text': text,
      'senderId': user.uid,
      'receiverId': widget.friendId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = _auth.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Colors.blue,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage:  (widget.friendProfilePic != null &&
            widget.friendProfilePic!.isNotEmpty)
            ? NetworkImage(widget.friendProfilePic!)
            : null,
              backgroundColor: Colors.grey.shade200,
              child: (widget.friendProfilePic == null ||
                  widget.friendProfilePic!.isEmpty)
                  ? Text(widget.friendName.isNotEmpty
                  ? widget.friendName[0].toUpperCase()
                  : '?')
                  : null,
            ),
            const SizedBox(
              width: 10,
            ),
            Text(
              widget.friendName,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          //Chat Messages
          Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('chats').doc(_chatId)
                .collection('messages').orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot){
                  if(snapshot.connectionState == ConnectionState.waiting){
                    return const Center(child: CircularProgressIndicator(),);
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Say hi 👋'));
                  }
                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    itemCount: messages.length,
                      itemBuilder: (context, index){
                        final msg = messages[index].data() as
                        Map<String, dynamic>;
                        final isSender = msg['senderId'] == currentUid;
                        final text = msg['text'] ?? '';
                        final timestamp = (msg['timestamp'] as Timestamp?)?.toDate();
                        
                        return Column(
                          crossAxisAlignment: isSender
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                          
                          children: [
                            BubbleNormal(
                                text: text,
                              isSender: isSender,
                              color: isSender
                              ?  const Color(0xFF1B97F3)
                                  : const Color(0xFFE8E8EE),
                              textStyle: TextStyle(
                                color: isSender ? Colors.white : Colors.black,
                                fontSize: 16,
                              ),
                              tail: true,
                            ),
                            if(timestamp != null)
                              Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  _formatTimestamp(timestamp),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        );
                      }
                  );
                },
              ),
          ),

          //Message input
          MessageBar(
            onSend: (message) => _sendMessage(message),
            actions: [
              InkWell(
                child: const Icon(
                  Icons.add,
                  color: Colors.black,
                  size: 24,
                ),
                onTap: (){},
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: InkWell(
                  child: const Icon(
                      Icons.camera_alt,
                    color: Colors.green,
                    size: 24,
                  ),
                  onTap: () {},
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } else if (diff.inDays == 1) {
      return "Yesterday";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }
}
