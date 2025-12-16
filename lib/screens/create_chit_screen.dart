import 'package:flutter/material.dart';
import '../models/chit.dart';
import '../state/chit_store.dart';
import 'add_entry_screen.dart';


class CreateChitScreen extends StatefulWidget {
  const CreateChitScreen({super.key});

  @override
  State<CreateChitScreen> createState() => _CreateChitScreenState();
}

class _CreateChitScreenState extends State<CreateChitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _membersCtrl = TextEditingController();

  int frequency = 1; // 1 / 2 / 3 months
  int startMonth = DateTime.now().month;
  int startYear = DateTime.now().year;

  // ================= SAVE =================

  void _saveChit() {
    if (!_formKey.currentState!.validate()) return;

    final chit = Chit(
      name: _nameCtrl.text.trim(),
      amount: int.parse(_amountCtrl.text),
      totalMembers: int.parse(_membersCtrl.text),
      frequency: frequency,
      startMonth: startMonth,
      startYear: startYear,
    );

    ChitStore.instance.chits.add(chit);

    // ✅ IMPORTANT: go to Add Entry screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AddEntryScreen(chit: chit),
      ),
    );
  }



  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Chit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _field(
                    controller: _nameCtrl,
                    label: 'Chit Name',
                    hint: 'Village Chit',
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _amountCtrl,
                    label: 'Chit Amount',
                    hint: '200000',
                    number: true,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _membersCtrl,
                    label: 'Total Members',
                    hint: '20',
                    number: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // START MONTH
          _card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Start Month'),
              subtitle: Text(_monthYear(startMonth, startYear)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickMonthYear,
            ),
          ),

          const SizedBox(height: 16),

          // FREQUENCY
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Frequency',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _freqChip(1),
                    const SizedBox(width: 12),
                    _freqChip(2),
                    const SizedBox(width: 12),
                    _freqChip(3),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _saveChit,
              child: const Text(
                'CREATE CHIT',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= COMPONENTS =================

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

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool number = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }

  Widget _freqChip(int value) {
    final selected = frequency == value;
    return Expanded(
      child: ChoiceChip(
        label: Text('Every $value month${value > 1 ? 's' : ''}'),
        selected: selected,
        onSelected: (_) => setState(() => frequency = value),
      ),
    );
  }

  // ================= MONTH PICKER =================

  void _pickMonthYear() async {
    final now = DateTime.now();
    int tempMonth = startMonth;
    int tempYear = startYear;

    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select Start Month',
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    children: List.generate(12, (i) {
                      final m = i + 1;
                      return ChoiceChip(
                        label: Text(_monthName(m)),
                        selected: tempMonth == m,
                        onSelected: (_) =>
                            setModal(() => tempMonth = m),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 8,
                    children: List.generate(5, (i) {
                      final y = now.year - 2 + i;
                      return ChoiceChip(
                        label: Text('$y'),
                        selected: tempYear == y,
                        onSelected: (_) =>
                            setModal(() => tempYear = y),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        'month': tempMonth,
                        'year': tempYear,
                      });
                    },
                    child: const Text('CONFIRM'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        startMonth = result['month']!;
        startYear = result['year']!;
      });
    }
  }

  String _monthYear(int m, int y) => '${_monthName(m)} $y';

  String _monthName(int m) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return months[m - 1];
  }
}
