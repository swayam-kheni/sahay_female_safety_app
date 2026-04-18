import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:safemate/child/bottom_page.dart';
import 'package:safemate/child/child_login_screen.dart';
import 'package:safemate/components/PrimaryButton.dart';
import 'package:safemate/components/custom_textfield.dart';
import 'package:safemate/utils/constants.dart';
import 'package:uuid/uuid.dart';

class CheckUserStatusBeforeChatOnProfile extends StatelessWidget {
  const CheckUserStatusBeforeChatOnProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.pink)));
        } else {
          if (snapshot.hasData) {
            return const ProfilePage();
          } else {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Fluttertoast.showToast(msg: 'Please login first');
            });
            return LoginScreen();
          }
        }
      },
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController nameC = TextEditingController();
  TextEditingController guardianEmailC = TextEditingController();
  TextEditingController childEmailC = TextEditingController();
  TextEditingController phoneC = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? id;
  String? profilePic;
  String? downloadUrl;
  bool isSaving = false;

  getDate() async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .get()
        .then((value) {
      setState(() {
        nameC.text = value['name'] ?? "";
        childEmailC.text = value['childEmail'] ?? "";
        guardianEmailC.text = value['guardiantEmail'] ?? "";
        phoneC.text = value['phone'] ?? "";
        profilePic = value['profilePic'];
      });
    });
  }

  @override
  void initState() {
    super.initState();
    getDate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7), // Apple-like soft grey
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.pink,
        title: const Text("MY PROFILE", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      drawer: _buildDrawer(),
      body: isSaving
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildProfileImage(),
              const SizedBox(height: 30),

              // Editable Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("  Account Information", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                child: CustomTextField(
                  controller: nameC,
                  hintText: "Full Name",
                  prefix: const Icon(Icons.person_outline, color: Colors.pink),
                  validate: (v) => v!.isEmpty ? 'Name is required' : null,
                ),
              ),

              const SizedBox(height: 20),

              // Read-only Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("  Security Details (Read-only)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
              const SizedBox(height: 10),
              _buildInfoCard(
                child: Column(
                  children: [
                    _buildReadOnlyField(childEmailC.text, Icons.email_outlined),
                    const Divider(),
                    _buildReadOnlyField(guardianEmailC.text, Icons.supervisor_account_outlined),
                    const Divider(),
                    _buildReadOnlyField(phoneC.text, Icons.phone_android_outlined),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              PrimaryButton(
                title: "SAVE CHANGES",
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    if (profilePic == null) {
                      Fluttertoast.showToast(msg: 'Please select a profile picture');
                    } else {
                      update();
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return Center(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(color: Colors.pink.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
              ],
            ),
            child: CircleAvatar(
              radius: 75,
              backgroundColor: Colors.grey[200],
              backgroundImage: profilePic == null
                  ? const AssetImage('assets/profile.jpg') as ImageProvider
                  : (profilePic!.contains('http')
                  ? NetworkImage(profilePic!)
                  : FileImage(File(profilePic!)) as ImageProvider),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 4,
            child: GestureDetector(
              onTap: () async {
                final XFile? pickImage = await ImagePicker()
                    .pickImage(source: ImageSource.gallery, imageQuality: 50);
                if (pickImage != null) {
                  setState(() {
                    profilePic = pickImage.path;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Colors.pink, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: child,
    );
  }

  Widget _buildReadOnlyField(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[400], size: 22),
          const SizedBox(width: 15),
          Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 15)),
          const Spacer(),
          Icon(Icons.lock_outline, color: Colors.grey[300], size: 16),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountEmail: Text(FirebaseAuth.instance.currentUser!.email ?? ""),
            accountName: Text(nameC.text, style: const TextStyle(fontWeight: FontWeight.bold)),
            decoration: const BoxDecoration(color: Colors.pink),
            currentAccountPicture: CircleAvatar(
              backgroundImage: const AssetImage('assets/profile.jpg') as ImageProvider,
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              tileColor: Colors.red[50],
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("SIGN OUT", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (mounted) goTo(context, LoginScreen());
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Future<String?> uploadImage(String filePath) async {
    if (filePath.contains('http')) return filePath; // No need to re-upload if it's already a URL
    try {
      final fileName = const Uuid().v4();
      final Reference fbStorage = FirebaseStorage.instance.ref('profile').child(fileName);
      final UploadTask uploadTask = fbStorage.putFile(File(filePath));
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      return null;
    }
  }

  update() async {
    setState(() => isSaving = true);
    String? finalUrl = await uploadImage(profilePic!);
    if (finalUrl != null) {
      Map<String, dynamic> data = {'name': nameC.text, 'profilePic': finalUrl};
      await FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .update(data);
      if (mounted) {
        setState(() => isSaving = false);
        goTo(context, BottomPage());
      }
    } else {
      setState(() => isSaving = false);
    }
  }
}