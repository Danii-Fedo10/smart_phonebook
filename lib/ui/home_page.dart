import 'package:flutter/material.dart';
import '../core/permissions.dart';
import '../services/contacts_service.dart';
import '../services/call_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = ContactsService();
  final _caller = CallService();
  final _controller = TextEditingController();
  List<ContactMatch> _results = [];
  bool _loading = true;
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await AppPermissions.requestContacts();
    if (!ok) {
      setState(() { _denied = true; _loading = false; });
      return;
    }
    await _service.load();
    setState(() {
      _results = _service.all.map((c) => ContactMatch(c, 1)).toList();
      _loading = false;
    });
  }

  void _onSearch(String q) {
    setState(() {
      _results = q.trim().isEmpty
          ? _service.all.map((c) => ContactMatch(c, 1)).toList()
          : _service.search(q);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_denied) {
      return const Scaffold(
          body: Center(child: Text('Eeyyama contacts barbaachisa.')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Phonebook')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onChanged: _onSearch,
              decoration: const InputDecoration(
                hintText: 'Maqaa barbaadi...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final c = _results[i].contact;
                final phone =
                    c.phones.isNotEmpty ? c.phones.first.number : '';
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(c.displayName),
                  subtitle: Text(phone),
                  trailing: const Icon(Icons.call, color: Colors.green),
                 onTap: phone.isEmpty
    ? null
    : () async {
        final messenger = ScaffoldMessenger.of(context);
        messenger.showSnackBar(
          SnackBar(content: Text('Calling ${c.displayName}...')),
        );
        final ok = await _caller.call(phone);
        if (!ok) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Call failed or permission denied')),
          );
        }
      },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}