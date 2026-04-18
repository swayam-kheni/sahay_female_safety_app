import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:safemate/chat_module/chat_screen.dart';
import 'package:safemate/child/bottom_screens/contacts_page.dart';
import 'package:safemate/child/child_login_screen.dart';
import 'package:safemate/parent/parent_home_screen.dart';
import '../../utils/constants.dart';

class CheckUserStatusBeforeChat extends StatelessWidget {
  const CheckUserStatusBeforeChat({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Colors.pink)),
          );
        } else {
          if (snapshot.hasData) {
            return StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .where("id", isEqualTo: FirebaseAuth.instance.currentUser!.uid)
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator(color: Colors.pink)),
                  );
                } else if (snap.hasData && snap.data!.docs.isNotEmpty) {
                  var userData = snap.data!.docs.first.data() as Map<String, dynamic>;
                  if (userData['type'] == "parent") {
                    return ParentHomeScreen();
                  } else {
                    return const ChatPage();
                  }
                }
                // Beautiful Error State instead of empty SizedBox
                return _buildErrorState(context, "User profile not found.");
              },
            );
          } else {
            // Use post frame callback to avoid showing toast during build
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Fluttertoast.showToast(msg: 'Please login first');
            });
            return LoginScreen();
          }
        }
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(error, style: TextStyle(color: Colors.grey[600], fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light professional background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.pink,
        title: const Text(
          "CHAT WITH GUARDIAN",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.white),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('type', isEqualTo: 'parent')
            .where('childEmail', isEqualTo: FirebaseAuth.instance.currentUser!.email)
            .snapshots(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: progressIndicator(context));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final d = snapshot.data!.docs[index];
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    onTap: () {
                      goTo(
                        context,
                        ChatScreen(
                          currentUserId: FirebaseAuth.instance.currentUser!.uid,
                          friendId: d.id,
                          friendName: d['name'],
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      backgroundColor: Colors.pink[100],
                      radius: 25,
                      child: Text(
                        d['name'].substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.pink),
                      ),
                    ),
                    title: Text(
                      d['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: const Text("Tap to start chatting"),
                    trailing: const Icon(Icons.chevron_right, color: Colors.pink),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.pink,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ContactsPage()),
          );
        },
        label: const Text("ADD CONTACT", style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://cdn-icons-png.flaticon.com/512/6598/6598519.png', // Modern placeholder
              height: 150,
              errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.chat_bubble_outline, size: 80, color: Colors.pink),
            ),
            const SizedBox(height: 20),
            const Text(
              "No Guardians Linked Yet",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "Ask your parent to register with your email: \n${FirebaseAuth.instance.currentUser!.email}",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
