import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:safemate/child/child_login_screen.dart';
import 'package:safemate/parent/parent_home_screen.dart';
import 'package:safemate/utils/constants.dart';
import '../components/PrimaryButton.dart';
import '../components/SecondaryButton.dart';
import '../components/custom_textfield.dart';
import '../model/user_model.dart';

class RegisterParentScreen extends StatefulWidget {
  @override
  State<RegisterParentScreen> createState() =>
      _RegisterParentScreenState();
}

class _RegisterParentScreenState
    extends State<RegisterParentScreen> {
  bool isPasswordShown = true;
  bool isRetypePasswordShown = true;

  final _formKey = GlobalKey<FormState>();
  final _formData = Map<String, Object>();
  bool isLoading = false;

  /// ---------------- FIREBASE LOGIC (UNCHANGED) ----------------
  _onSubmit() async {
    _formKey.currentState!.save();

    if (_formData['password'] != _formData['rpassword']) {
      dialogueBox(
          context, 'Password and retype password should be equal');
      return;
    }

    try {
      setState(() => isLoading = true);

      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _formData['gemail'].toString(),
        password: _formData['password'].toString(),
      );

      if (userCredential.user != null) {
        final v = userCredential.user!.uid;

        DocumentReference<Map<String, dynamic>> db =
        FirebaseFirestore.instance.collection('users').doc(v);

        final user = UserModel(
          name: _formData['name'].toString(),
          phone: _formData['phone'].toString(),
          childEmail: _formData['cemail'].toString(),
          guardianEmail: _formData['gemail'].toString(),
          id: v,
          type: 'parent',
        );

        await db.set(user.toJson());

        goTo(context, ParentHomeScreen());
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        dialogueBox(context, 'Password is too weak.');
      } else if (e.code == 'email-already-in-use') {
        dialogueBox(
            context, 'Account already exists for this email.');
      }
    } catch (e) {
      dialogueBox(context, e.toString());
    }

    setState(() => isLoading = false);
  }

  /// ---------------- UI ----------------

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
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 25),
                  _buildFormCard(),
                  const SizedBox(height: 20),

                  SecondaryButton(
                    title: 'Login with your account',
                    onPressed: () {
                      goTo(context, LoginScreen());
                    },
                  ),
                ],
              ),
            ),
          ),

          /// Loader
          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child: CircularProgressIndicator(
                  valueColor:
                  AlwaysStoppedAnimation<Color>(kColorRed),
                ),
              ),
            ),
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
          "Create Parent Account",
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          "Protect and stay connected",
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard() {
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
              hintText: 'Full Name',
              textInputAction: TextInputAction.next,
              keyboardtype: TextInputType.name,
              prefix: const Icon(Icons.person_outline),
              onsave: (v) => _formData['name'] = v ?? "",
              validate: (v) =>
              v!.isEmpty ? 'Enter name' : null,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Phone Number',
              textInputAction: TextInputAction.next,
              keyboardtype: TextInputType.phone,
              prefix: const Icon(Icons.phone_outlined),
              onsave: (v) => _formData['phone'] = v ?? "",
              validate: (v) =>
              v!.length < 10 ? 'Invalid phone number' : null,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Your Email',
              textInputAction: TextInputAction.next,
              keyboardtype: TextInputType.emailAddress,
              prefix: const Icon(Icons.email_outlined),
              onsave: (v) => _formData['gemail'] = v ?? "",
              validate: (v) =>
              !v!.contains("@") ? 'Invalid email' : null,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Child Email',
              textInputAction: TextInputAction.next,
              keyboardtype: TextInputType.emailAddress,
              prefix:
              const Icon(Icons.supervisor_account_outlined),
              onsave: (v) => _formData['cemail'] = v ?? "",
              validate: (v) =>
              !v!.contains("@") ? 'Invalid email' : null,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Password',
              isPassword: isPasswordShown,
              prefix: const Icon(Icons.lock_outline),
              onsave: (v) => _formData['password'] = v ?? "",
              validate: (v) =>
              v!.length < 6 ? 'Minimum 6 characters' : null,
              suffix: IconButton(
                onPressed: () => setState(
                        () => isPasswordShown = !isPasswordShown),
                icon: Icon(isPasswordShown
                    ? Icons.visibility_off
                    : Icons.visibility),
              ),
            ),

            const SizedBox(height: 16),

            CustomTextField(
              hintText: 'Confirm Password',
              isPassword: isRetypePasswordShown,
              prefix: const Icon(Icons.lock_outline),
              onsave: (v) => _formData['rpassword'] = v ?? "",
              validate: (v) =>
              v!.length < 6 ? 'Minimum 6 characters' : null,
              suffix: IconButton(
                onPressed: () => setState(() =>
                isRetypePasswordShown =
                !isRetypePasswordShown),
                icon: Icon(isRetypePasswordShown
                    ? Icons.visibility_off
                    : Icons.visibility),
              ),
            ),

            const SizedBox(height: 25),

            PrimaryButton(
              title: 'CREATE ACCOUNT',
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _onSubmit();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}