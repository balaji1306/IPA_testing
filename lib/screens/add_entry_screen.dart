import 'package:flutter/material.dart';
import '../models/chit.dart';
import '../models/chit_entry.dart';
import '../state/person_store.dart';

class AddEntryScreen extends StatefulWidget {
  final Chit chit;

  const AddEntryScreen({
    super.key,
    required this.chit,
  });

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _shareCtrl = TextEditingController(text: '1');

  // ✅ Selected person from dropdown
  late String selectedPerson;

  @override
  void initState() {
    super.initState();
    selectedPerson = PersonStore.instance.people.first;
  }

  // ================= ADD ENTRY =================

  void _addEntry() {
    final shares = int.tryParse(_shareCtrl.text) ?? 1;

    widget.chit.entries.add(
      ChitEntry(
        name: selectedPerson,
        shareCount: shares,
        receivedAmount: widget.chit.amount,
      ),
    );

    _shareCtrl.text = '1';
    setState(() {});
  }

  void _done() {
    Navigator.pop(context, true);
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final entries = widget.chit.entries;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Entries')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== CONTEXT =====
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chit.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '₹${widget.chit.amount} • ${widget.chit.totalMembers} Members',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ===== ADD ENTRY FORM =====
          _card(
            child: Column(
              children: [
                // ✅ PERSON DROPDOWN
                DropdownButtonFormField<String>(
                  value: selectedPerson,
                  decoration: const InputDecoration(
                    labelText: 'Person',
                  ),
                  items: [
                    ...PersonStore.instance.people.map(
                          (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p),
                      ),
                    ),
                    const DropdownMenuItem(
                      value: '__add__',
                      child: Text('+ Add New Person'),
                    ),
                  ],
                  onChanged: (value) async {
                    if (value == '__add__') {
                      final name = await _addPersonDialog();
                      if (name != null && name.isNotEmpty) {
                        PersonStore.instance.addPerson(name);
                        setState(() => selectedPerson = name);
                      }
                    } else if (value != null) {
                      setState(() => selectedPerson = value);
                    }
                  },
                ),

                const SizedBox(height: 12),

                // SHARE COUNT
                TextField(
                  controller: _shareCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of Entries',
                    hintText: '1',
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addEntry,
                    child: const Text('ADD ENTRY'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ===== ENTRY LIST =====
          if (entries.isNotEmpty) ...[
            const Text(
              'Added Entries',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...entries.map(_entryTile),
          ],
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: entries.isEmpty ? null : _done,
            child: const Text(
              'DONE',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _entryTile(ChitEntry e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F2B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            e.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            '${e.shareCount} Entry',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // ===== ADD PERSON DIALOG =====
  Future<String?> _addPersonDialog() {
    final ctrl = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Person'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
