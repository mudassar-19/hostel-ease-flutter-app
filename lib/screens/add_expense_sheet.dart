import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';

class AddExpenseSheet extends StatefulWidget {
  final String roomId;
  final String currentUserId;
  final String currentUserName;

  const AddExpenseSheet({
    super.key,
    required this.roomId,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _loadingRoommates = true;
  String? _error;
  List<Map<String, String>> _roommates = [];

  String? _selectedPayerId;
  String? _selectedPayerName;
  final Set<String> _selectedParticipantIds = {};

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadRoommates();
  }

  Future<void> _loadRoommates() async {
    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        setState(() {
          _error = 'User not logged in';
          _loadingRoommates = false;
        });
        return;
      }

      final snap = await FirebaseFirestore.instance
          .collection('users')
          .where('roomNumber', isEqualTo: widget.roomId)
          .where('role', isEqualTo: 'resident')
          .get(); // [web:147][web:177]

      final list = <Map<String, String>>[];

      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final name =
        (data['name'] ?? data['fullName'] ?? 'Unknown') as String;
        list.add({
          'id': doc.id,
          'name': name,
        });
      }

      // ensure current user present
      if (!list.any((m) => m['id'] == widget.currentUserId)) {
        list.add({
          'id': widget.currentUserId,
          'name': widget.currentUserName,
        });
      }

      setState(() {
        _roommates = list;
        _selectedPayerId = widget.currentUserId;
        _selectedPayerName = widget.currentUserName;
        _selectedParticipantIds
          ..clear()
          ..addAll(list.map((m) => m['id']!)); // all selected by default
        _loadingRoommates = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load roommates: $e';
        _loadingRoommates = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;

    final desc = _descController.text.trim();
    final amountStr = _amountController.text.trim();
    if (desc.isEmpty || amountStr.isEmpty) {
      _showSnack('Please fill description and amount');
      return;
    }
    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      _showSnack('Please enter a valid amount');
      return;
    }
    if (_selectedPayerId == null) {
      _showSnack('Please select who paid');
      return;
    }
    if (_selectedParticipantIds.length < 2) {
      _showSnack('Select at least two participants');
      return;
    }

    final perShare = amount / _selectedParticipantIds.length;

    setState(() {
      _submitting = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('roommate_expenses')
          .add({
        'roomId': widget.roomId,
        'description': desc,
        'totalAmount': amount,
        'paidByUserId': _selectedPayerId,
        'paidByName': _selectedPayerName,
        'participants': _selectedParticipantIds.toList(),
        'perShareAmount': perShare,
        'createdAt': FieldValue.serverTimestamp(),
        'statusByUser': {
          for (final id in _selectedParticipantIds) id: 'unsettled',
        },

      }); // [web:51][web:159]

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
      });
      _showSnack('Failed to add expense: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: bottomInset + 16,
      ),
      child: _loadingRoommates
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Text(
          _error!,
          style: AppTextStyles.bodyMedium(context),
        ),
      )
          : SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Expense',
              style: AppTextStyles.heading2(context),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              decoration: AppDecorations.inputDecoration(
                label: 'Description',
                context: context,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              decoration: AppDecorations.inputDecoration(
                label: 'Amount',
                context: context,
              ),
              keyboardType:
              const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Paid by',
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedPayerId,
              decoration: AppDecorations.inputDecoration(
                label: 'Select payer',
                context: context,
              ),
              items: _roommates
                  .map(
                    (m) => DropdownMenuItem<String>(
                  value: m['id'],
                  child: Text(m['name']!),
                ),
              )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPayerId = value;
                  _selectedPayerName = _roommates
                      .firstWhere(
                        (m) => m['id'] == value,
                    orElse: () => {
                      'name': widget.currentUserName,
                    },
                  )['name'];
                });
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Participants',
              style: AppTextStyles.bodyMedium(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: _roommates.map((m) {
                final id = m['id']!;
                final isSelected =
                _selectedParticipantIds.contains(id);
                return CheckboxListTile(
                  value: isSelected,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _selectedParticipantIds.add(id);
                      } else {
                        _selectedParticipantIds.remove(id);
                      }
                    });
                  },
                  title: Text(m['name']!),
                  dense: true,
                  controlAffinity:
                  ListTileControlAffinity.leading,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            AppButtons.primaryButton(
              text: _submitting ? 'Adding...' : 'Add Expense',
              onPressed: _submitting ? () {} : _submit,
              context: context,
            ),
          ],
        ),
      ),
    );
  }
}
