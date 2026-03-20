import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:image_picker/image_picker.dart';

class AddContactPage extends StatefulWidget {
  const AddContactPage({super.key});

  @override
  State<AddContactPage> createState() => _AddContactPageState();
}

class _AddContactPageState extends State<AddContactPage> {
  final _formKey = GlobalKey<FormState>();

// empty textfield values
  String _firstName = '';
  String _lastName = '';
  String _phoneNumber = '';
  String _email = '';

// profile picture
  File? _imageFile;

//checker if contact already exists
  bool _alreadySaved = false;

// validates all input before saving
  Future<void> _save() async {
    bool valid = _formKey.currentState!.validate();
    if (!valid) return;

    _formKey.currentState!.save();

//checks if not saved yet to built the contact object
    if (!_alreadySaved) {
      final contact = Contact(
        name: Name(first: _firstName, last: _lastName),
        phones: [Phone(number: _phoneNumber)],
        emails: _email.isNotEmpty ? [Email(address: _email)] : [],
      );


// save contact to the device
      await FlutterContacts.create(contact);
      setState(() => _alreadySaved = true);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Contact"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // profile picture with the clickable icon on the left
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : null,
                    child: _imageFile == null
                        ? const Icon(Icons.person, size: 48, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  //clickable icon to take picture
                  IconButton(
                    onPressed: () async {
                      final image = await ImagePicker().pickImage(
                        source: ImageSource.camera,
                      );
                      // set profile picture
                      setState(() {
                        _imageFile = image == null ? null : File(image.path);
                      });
                    },
                    icon: const Icon(Icons.camera_alt),
                  ),
                ],
              ),
              const SizedBox(height: 20),

// first name form field; required
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "First Name",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (val) => _firstName = val?.trim() ?? '',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "First name is required.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

// last name form field; optional
              TextFormField(
                decoration: const InputDecoration(
                  labelText: "Last Name",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (val) => _lastName = val?.trim() ?? '',
              ),
              const SizedBox(height: 12),

//phone number field ; required
              TextFormField(
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (val) => _phoneNumber = val?.trim() ?? '',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Phone number is required.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

// email form field; optional
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (val) => _email = val?.trim() ?? '',
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _save,
                child: const Text("Add Contact"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}