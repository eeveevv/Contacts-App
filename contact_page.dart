import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  Contact? _contact;
  bool _loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadContact();
  }

  Future<void> _loadContact() async {
    final id = ModalRoute.of(context)!.settings.arguments as String;

    final contact = await FlutterContacts.get(id, properties: ContactProperties.all);

    setState(() {
      _contact = contact;
      _loading = false;
    });
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Contact"),
        content: Text("Are you sure you want to delete ${_contact!.displayName}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    await FlutterContacts.delete(_contact!.id!);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

// extract individual fields from the contact
    final contact = _contact!;
    final firstName = contact.name?.first ?? '';
    final lastName = contact.name?.last ?? '';
    final phone = contact.phones.isNotEmpty ? contact.phones.first.number : '';
    final email = contact.emails.isNotEmpty ? contact.emails.first.address : '';

    return Scaffold(
      appBar: AppBar(
      title: Text(contact.displayName ?? ''),        
      backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detail("First name: $firstName"),
            _detail("Last name: $lastName"),
            _detail("Phone number: $phone"),
            _detail("Email address: $email"),
          ],
        ),
      ),
      // delete button at the bottom
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: _confirmDelete,
          child: const Text("Delete Contact"),
        ),
      ),
    );
  }

  Widget _detail(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(text, style: const TextStyle(fontSize: 16)),
      );
}