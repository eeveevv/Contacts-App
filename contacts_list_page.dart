import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactsListPage extends StatefulWidget {
  const ContactsListPage({super.key});

  @override
  State<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends State<ContactsListPage> {
  List<Contact> _contacts = []; // list of all the contacts retrieved from the device
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts(); // load contacts when app is opened
  }

  Future<void> _loadContacts() async {
    setState(() => _loading = true);

    // asks for permission to get and create cntacts before accessing the phone's contacts
    final status = await FlutterContacts.permissions.request(PermissionType.readWrite);
    if (status != PermissionStatus.granted) {
      // if not permitted, stop loading
      setState(() => _loading = false);
      return;
    }

// get all contacts but only the id and dipslay name
    final contacts = await FlutterContacts.getAll();

// update page with fetched contacts
    setState(() {
      _contacts = contacts;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    }
    // if no contacts were saved before 
    else if (_contacts.isEmpty) { 
      body = const Center(
        child: Text("No contacts yet. Try adding some!", style: TextStyle(fontSize: 16)),
      );
    } 
    // if contacts were saved, show contacts
    else {
      body = ListView.builder(
        itemCount: _contacts.length,
        itemBuilder: (context, i) {
          return ListTile(
          title: Text(_contacts[i].displayName ?? ''),            
          onTap: () async {
              await Navigator.pushNamed(
                context,
                '/contact',
                arguments: _contacts[i].id,
              );
              _loadContacts(); //refresh contacts
            },
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Own Contacts App"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.pushNamed(context, '/add');
          _loadContacts(); 
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}