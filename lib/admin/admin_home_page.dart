import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:safemate/child/child_login_screen.dart';
import 'package:safemate/parent/parent_review_watching.dart';
import 'package:safemate/utils/constants.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  // Helper method for deleting users with a confirmation dialog
  Future<void> _deleteUser(BuildContext context, String docId, String name) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to remove $name from the system?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm) {
      await FirebaseFirestore.instance.collection('users').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$name deleted")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        drawer: Drawer(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.pink, Colors.pinkAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                accountEmail: const Text("System Administrator", style: TextStyle(fontSize: 14)),
                accountName: const Text("ADMIN PANEL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.admin_panel_settings, size: 45, color: Colors.pink),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.rate_review_outlined, color: Colors.pink),
                title: const Text("View Reviews"),
                onTap: () => goTo(context, const Patent_Review_Page()),
              ),
              const Divider(),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: const Text("Sign Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  goTo(context, LoginScreen());
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.pink,
          title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,)),
          centerTitle: true,
          bottom: const TabBar(
            labelColor: Colors.white,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            tabs: [
              Tab(icon: Icon(Icons.child_care), text: "Children"),
              Tab(icon: Icon(Icons.supervisor_account), text: "Parents"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildUserList('child'),
            _buildUserList('parent'),
          ],
        ),
      ),
    );
  }

  Widget _buildUserList(String userType) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('type', isEqualTo: userType)
          .snapshots(),
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (!snapshot.hasData) {
          return Center(child: progressIndicator(context));
        }
        if (snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_off_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 10),
                Text("No ${userType}s registered yet", style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (BuildContext context, int index) {
            final d = snapshot.data!.docs[index];
            final name = d['name'] ?? 'No Name';

            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: userType == 'child' ? Colors.blue[100] : Colors.green[100],
                  child: Icon(
                    userType == 'child' ? Icons.face : Icons.person,
                    color: userType == 'child' ? Colors.blue : Colors.green,
                  ),
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text("ID: ${d.id.substring(0, 8)}..."),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => _deleteUser(context, d.id, name),
                ),
              ),
            );
          },
        );
      },
    );
  }
}