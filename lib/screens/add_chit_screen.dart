import 'package:flutter/material.dart';

class AddChitScreen extends StatefulWidget {
  const AddChitScreen({super.key});

  @override
  State<AddChitScreen> createState() => _AddChitScreenState();
}

class _AddChitScreenState extends State<AddChitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _peopleController = TextEditingController();
  final _tenureController = TextEditingController();

  DateTime? _startDate;

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  void _saveChit() {
    if (_formKey.currentState!.validate() && _startDate != null) {
      final name = _nameController.text;
      final amount = double.parse(_amountController.text);
      final people = int.parse(_peopleController.text);
      final tenure = int.parse(_tenureController.text);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Chit Saved: $name | ₹$amount | People: $people | Tenure: $tenure',
          ),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Chit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Chit Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Enter chit name' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Chit Amount (₹)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Enter amount' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _peopleController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total People',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  // Auto set tenure = total people
                  _tenureController.text = value;
                },
                validator: (v) => v!.isEmpty ? 'Enter total people' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _tenureController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Tenure (months)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Enter tenure' : null,
              ),
              const SizedBox(height: 16),

              ListTile(
                title: Text(
                  _startDate == null
                      ? 'Select Start Date'
                      : 'Start Date: ${_startDate!.toLocal().toString().split(' ')[0]}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveChit,
                  child: const Text('Save Chit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
