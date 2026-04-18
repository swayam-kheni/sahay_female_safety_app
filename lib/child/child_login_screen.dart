import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:safemate/admin/admin_home_page.dart';
import 'package:safemate/child/bottom_page.dart';
import 'package:safemate/child/register_child.dart';
import 'package:safemate/components/PrimaryButton.dart';
import 'package:safemate/components/SecondaryButton.dart';
import 'package:safemate/components/custom_textfield.dart';
import 'package:safemate/db/share_pref.dart';
import 'package:safemate/parent/parent_home_screen.dart';
import 'package:safemate/parent/parent_register_screen.dart';
import 'package:safemate/utils/constants.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool isPasswordShown = true;
  final _formKey = GlobalKey<FormState>();
  final _formData = Map<String, Object>();
  bool isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_formData['email'] == 'admin@gmail.com' &&
        _formData['password'] == 'admin123') {
      goTo(context, AdminHomePage());
      return;
    }

    setState(() => isLoading = true);

    try {
      UserCredential userCredential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _formData['email'].toString().trim(),
        password: _formData['password'].toString(),
      );

      if (userCredential.user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        if (doc.exists) {
          final userType = doc['type'];

          if (userType == 'parent') {
            await MySharedPrefference.saveUserType('parent');
            goTo(context, ParentHomeScreen());
          } else {
            await MySharedPrefference.saveUserType('child');
            goTo(context, BottomPage());
          }
        } else {
          dialogueBox(context, 'User data not found.');
        }
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed. Please try again.';
      if (e.code == 'user-not-found') {
        message = 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password provided.';
      }
      dialogueBox(context, message);
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [

          /// Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFF4B5C),
                  Color(0xFFFF7A7A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          /// Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildLoginCard(),
                ],
              ),
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(kColorRed),
                ),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: 20),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 15,
                offset: const Offset(0, 6),
              )
            ],
          ),
          padding: const EdgeInsets.all(18),
          child: Image.asset(
            'assets/logo.png',
            height: 70,
            width: 70,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          "Welcome Back",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          "Login to continue",
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 25,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [

            CustomTextField(
              hintText: 'Email Address',
              controller: _emailController,
              textInputAction: TextInputAction.next,
              keyboardtype: TextInputType.emailAddress,
              prefix: const Icon(Icons.email_outlined),
              onsave: (email) => _formData['email'] = email ?? "",
              validate: (email) {
                if (email == null ||
                    email.trim().isEmpty ||
                    !RegExp(
                        r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                        .hasMatch(email)) {
                  return 'Enter valid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Password',
              controller: _passwordController,
              isPassword: isPasswordShown,
              prefix: const Icon(Icons.lock_outline),
              onsave: (password) =>
              _formData['password'] = password ?? "",
              validate: (password) {
                if (password == null ||
                    password.isEmpty ||
                    password.length < 6) {
                  return 'Minimum 6 characters required';
                }
                return null;
              },
              suffix: IconButton(
                onPressed: () =>
                    setState(() => isPasswordShown = !isPasswordShown),
                icon: Icon(
                    isPasswordShown
                        ? Icons.visibility_off
                        : Icons.visibility),
              ),
            ),

            const SizedBox(height: 8),

            Align(
              alignment: Alignment.centerRight,
              child: SecondaryButton(
                title: 'Forgot Password?',
                onPressed: () {
                  goTo(context, RegisterChildScreen());
                },
              ),
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              title: 'LOGIN',
              onPressed: _onSubmit,
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account?"),
                const SizedBox(width: 6),
                SecondaryButton(
                  title: 'Register',
                  onPressed: () {
                    _showRegisterOptions(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRegisterOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              const Text(
                'Create a New Account',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),

              const SizedBox(height: 20),

              ListTile(
                leading:
                const Icon(Icons.child_care, color: kColorRed),
                title: const Text('Register as Child'),
                onTap: () {
                  Navigator.pop(context);
                  goTo(context, RegisterChildScreen());
                },
              ),

              const Divider(),

              ListTile(
                leading: const Icon(Icons.supervisor_account,
                    color: kColorRed),
                title: const Text('Register as Parent'),
                onTap: () {
                  Navigator.pop(context);
                  goTo(context, RegisterParentScreen());
                },
              ),
            ],
          ),
        );
      },
    );
  }
}