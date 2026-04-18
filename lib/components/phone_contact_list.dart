import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:url_launcher/url_launcher_string.dart';

class FlutterContactsExample extends StatefulWidget {
  @override
  _FlutterContactsExampleState createState() => _FlutterContactsExampleState();
}

class _FlutterContactsExampleState extends State<FlutterContactsExample> {
  List<Contact>? _contacts;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  Future _fetchContacts() async {
    if (!await FlutterContacts.requestPermission(readonly: true)) {
      setState(() => _permissionDenied = true);
    } else {
      final contacts = await FlutterContacts.getContacts(withProperties: true);
      setState(() => _contacts = contacts);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Professional light grey background
      // appBar: AppBar(
      //   title: const Text("Emergency Contacts",
      //       style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      //   backgroundColor: Colors.white,
      //   elevation: 0,
      //   centerTitle: true,
      // ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_permissionDenied) return const Center(child: Text('Permission denied'));
    if (_contacts == null) return const Center(child: CircularProgressIndicator(color: Colors.pink));

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: _contacts!.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        String name = _contacts![i].displayName;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: Colors.pink.shade50,
              backgroundImage: const AssetImage('assets/contact_profile.jpg'),
              child: name.isEmpty ? const Icon(Icons.person, color: Colors.pink) : null,
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3436),
              ),
            ),
            subtitle: Text(
              _contacts![i].phones.isNotEmpty ? _contacts![i].phones.first.number : "No number",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            trailing: Container(
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.pink),
                onPressed: () async {
                  final fullContact = await FlutterContacts.getContact(_contacts![i].id);
                  if (fullContact != null) {
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ContactPage(fullContact))
                    );
                  }
                },
              ),
            ),
            onTap: () async {
              final fullContact = await FlutterContacts.getContact(_contacts![i].id);
              if (fullContact != null) {
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ContactPage(fullContact))
                );
              }
            },
          ),
        );
      },
    );
  }
}

class ContactPage extends StatelessWidget {
  final Contact contact;
  ContactPage(this.contact);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Profile Header
            const CircleAvatar(
              radius: 60,
              backgroundImage: AssetImage('assets/contact_profile.jpg'),
            ),
            const SizedBox(height: 16),
            Text(
              contact.displayName,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Trusted Contact",
              style: TextStyle(color: Colors.pink.shade400, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 32),

            // Info Cards
            _buildInfoTile(Icons.phone_outlined, "Phone", contact.phones.isNotEmpty ? contact.phones.first.number : "N/A"),
            _buildInfoTile(Icons.person_outline, "First Name", contact.name.first),
            _buildInfoTile(Icons.person_outline, "Last Name", contact.name.last),

            const SizedBox(height: 40),

            // Action Button
            SizedBox(
              height: 60,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (contact.phones.isNotEmpty) {
                    launchUrlString("tel://${contact.phones.first.number}");
                  }
                },
                icon: const Icon(Icons.call, color: Colors.white),
                label: const Text("START VOICE CALL",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 4,
                  shadowColor: Colors.green.withOpacity(0.4),
                ),
              ),
            ),

            const SizedBox(height: 15.0,),

            SizedBox(
              height: 60,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (contact.phones.isNotEmpty) {
                    launchUrlString("sms:${contact.phones.first.number}");
                  }
                },
                icon: const Icon(Icons.message_rounded, color: Colors.white),
                label: const Text("SEND MESSAGE",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007AFF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 4,
                  shadowColor: Colors.green.withOpacity(0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.pink.shade300, size: 24),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}