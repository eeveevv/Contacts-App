import 'package:flutter/material.dart';
import 'package:my_app/contacts_list_page.dart';
import 'package:my_app/add_contact_page.dart';
import 'package:my_app/contact_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exercise 6',
      initialRoute: '/',
      routes: {
        '/':        (context) => const ContactsListPage(),
        '/add':     (context) => const AddContactPage(),
        '/contact': (context) => const ContactPage(),
      },
    );
  }
}