// lib/screens/chat_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';
import 'package:vartalap/screens/circleAvater_screen.dart';
import 'package:vartalap/screens/messaging_screen.dart';
import 'package:vartalap/slid.dart';

class ChatScreen extends StatefulWidget {
  static const id = 'chat_screen';
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _query = _searchController.text.trim());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>> get usersRef =>
      FirebaseFirestore.instance.collection('users').withConverter<Map<String, dynamic>>(
        fromFirestore: (snap, _) => snap.data() as Map<String, dynamic>,
        toFirestore: (map, _) => map,
      );

  Query<Map<String, dynamic>> _buildQuery(String q) {
    final end = '$q\uf8ff';
    if (q.contains('@')) {
      return usersRef.orderBy('email').startAt([q]).endAt([end]).limit(50);
    } else {
      return usersRef.orderBy('fullName').startAt([q]).endAt([end]).limit(50);
    }
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fetchUsersByIds(List<String> ids) async {
    final chunks = <List<String>>[];
    for (var i = 0; i < ids.length; i += 10) {
      chunks.add(ids.sublist(i, i + 10 > ids.length ? ids.length : i + 10));
    }

    final List<QueryDocumentSnapshot<Map<String, dynamic>>> results = [];
    for (final chunk in chunks) {
      final snap = await usersRef.where(FieldPath.documentId, whereIn: chunk).get();
      results.addAll(snap.docs);
    }
    return results;
  }

  Future<void> _addDefault(String currentUid, String otherUid) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(currentUid);
      await userDoc.set({
        'defaultContacts': FieldValue.arrayUnion([otherUid])
      }, SetOptions(merge: true));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to chatscreen')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add: $e')));
    }
  }

  Future<void> _removeDefault(String currentUid, String otherUid) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(currentUid);
      await userDoc.set({
        'defaultContacts': FieldValue.arrayRemove([otherUid])
      }, SetOptions(merge: true));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed from chatscreen')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to remove: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Text('Please sign in to see and save users', style: TextStyle(fontSize: 16)),
          ),
        ),
      );
    }
    final currentUid = currentUser.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, top: 7, bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Chats', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                      InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => CircleavaterScreen()));
                        },
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(Icons.person, size: 25, color: Colors.blue.shade700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search by name or email',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            FocusScope.of(context).unfocus();
                          },
                        )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // results area
          Expanded(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUid)
                  .withConverter<Map<String, dynamic>>(
                fromFirestore: (snap, _) => snap.data() as Map<String, dynamic>,
                toFirestore: (map, _) => map,
              )
                  .snapshots(),
              builder: (context, currentSnap) {
                if (currentSnap.hasError) {
                  return Center(child: Text('Error: ${currentSnap.error}'));
                }
                if (!currentSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentData = currentSnap.data!.data() ?? <String, dynamic>{};
                final List<String> defaultContacts = (currentData['defaultContacts'] is List)
                    ? List<String>.from(currentData['defaultContacts'] as List)
                    : <String>[];

                // when query empty, show saved/default contacts
                if (_query.isEmpty) {
                  if (defaultContacts.isEmpty) {
                    return const Center(child: Text('No default users saved'));
                  }

                  return FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
                    future: _fetchUsersByIds(defaultContacts),
                    builder: (context, fb) {
                      if (fb.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (fb.hasError) {
                        return Center(child: Text('Error: ${fb.error}'));
                      }
                      final docs = fb.data ?? [];

                      if (docs.isEmpty) {
                        return const Center(child: Text('No default users found'));
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();
                          final name = (data['fullName'] as String?) ?? 'No name';
                          final email = (data['email'] as String?) ?? 'No email';
                          final userId = doc.id;
                          final isSaved = defaultContacts.contains(userId);

                          return ListTile(
                            leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
                            title: Text(name),
                            subtitle: Text(email),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'add') {
                                  if (!isSaved) await _addDefault(currentUid, userId);
                                  else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Already in chatscreen')));
                                } else if (value == 'remove') {
                                  if (isSaved) await _removeDefault(currentUid, userId);
                                  else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not in chatscreen')));
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(value: 'add', child: Row(children: [Icon(Icons.add, size: 18), const SizedBox(width: 8), const Text('Add to chatscreen')])),
                                PopupMenuItem(value: 'remove', child: Row(children: [Icon(Icons.remove_circle_outline, size: 18), const SizedBox(width: 8), const Text('Remove from chatscreen')])),
                              ],
                              icon: const Icon(Icons.more_vert),
                            ),
                            onTap: () {
                              //ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tapped $name — $email')));
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MessagingScreen(
                                    friendId: userId,
                                    friendName: name,
                                    friendProfilePic: (data['profilePic'] ?? '') as String?,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                }

                // when there is a query, show search results
                final query = _buildQuery(_query);
                return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: query.snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return Center(child: Text('Error: ${snap.error}'));
                    }
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snap.data?.docs ?? [];
                    final filtered = docs.where((d) => d.id != currentUid).toList();

                    if (filtered.isEmpty) {
                      return const Center(child: Text('No users found'));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final doc = filtered[index];
                        final data = doc.data();
                        final name = (data['fullName'] as String?) ?? (data['displayName'] as String?) ?? 'No name';
                        final email = (data['email'] as String?) ?? 'No email';
                        final userId = doc.id;
                        final isSaved = defaultContacts.contains(userId);

                        return ListTile(
                          leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
                          title: Text(name),
                          subtitle: Text(email),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'add') {
                                if (!isSaved) await _addDefault(currentUid, userId);
                                else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Already in chatscreen')));
                              } else if (value == 'remove') {
                                if (isSaved) await _removeDefault(currentUid, userId);
                                else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not in chatscreen')));
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(value: 'add', child: Row(children: [Icon(Icons.add, size: 18), const SizedBox(width: 8), const Text('Add to chatscreen')])),
                              PopupMenuItem(value: 'remove', child: Row(children: [Icon(Icons.remove_circle_outline, size: 18), const SizedBox(width: 8), const Text('Remove from chatscreen')])),
                            ],
                            icon: const Icon(Icons.more_vert),
                          ),
                          onTap: () {
                            //ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tapped $name — $email')));
                            setState(() {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MessagingScreen(
                                    friendId: userId,
                                    friendName: name,
                                    friendProfilePic: (data['profilePic'] ?? '') as String?,
                                  ),
                                ),
                              );

                            });
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
