import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../style.dart';
import '../routes.dart';
import 'add_expense_sheet.dart';

class ExpenseDivisionScreen extends StatefulWidget {
  const ExpenseDivisionScreen({super.key});

  @override
  State<ExpenseDivisionScreen> createState() => _ExpenseDivisionScreenState();
}

class _ExpenseDivisionScreenState extends State<ExpenseDivisionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String? _roomId;
  String? _userId;
  String? _userName;
  bool _loadingUser = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        setState(() {
          _error = 'User not logged in';
          _loadingUser = false;
        });
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(authUser.uid)
          .get();

      if (!userDoc.exists) {
        setState(() {
          _error = 'User profile not found';
          _loadingUser = false;
        });
        return;
      }

      final data = userDoc.data() as Map<String, dynamic>;
      setState(() {
        _userId = authUser.uid;
        _userName = (data['name'] ?? data['fullName'] ?? 'You') as String;
        _roomId = data['roomNumber'] as String?;
        _loadingUser = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load user: $e';
        _loadingUser = false;
      });
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _expensesStream() {
    if (_roomId == null || _roomId!.trim().isEmpty) {
      return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    }
    return FirebaseFirestore.instance
        .collection('roommate_expenses')
        .where('roomId', isEqualTo: _roomId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> _markAsPaid(String expenseId) async {
    if (_userId == null) return;
    await FirebaseFirestore.instance
        .collection('roommate_expenses')
        .doc(expenseId)
        .update({
      'statusByUser.$_userId': 'settled',
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingUser) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Roommate Expenses'),
        ),
        body: Center(
          child: Text(
            _error!,
            style: AppTextStyles.bodyMedium(context),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Roommate Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.group),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.infoDisplay),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _expensesStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading expenses',
                style: AppTextStyles.bodyMedium(context),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          final List<Map<String, dynamic>> all = [];
          double totalYouOwe = 0;
          double totalYouAreOwed = 0;

          for (final doc in docs) {
            final data = doc.data();
            final expense = _buildExpenseViewModel(doc.id, data);

            // If this expense has no remaining effect on you, hide it
            if ((expense['youOwe'] as double) == 0.0 &&
                (expense['youAreOwed'] as double) == 0.0) {
              continue;
            }

            all.add(expense);
            totalYouOwe += expense['youOwe'] as double;
            totalYouAreOwed += expense['youAreOwed'] as double;
          }

          final youOweList =
          all.where((e) => (e['youOwe'] as double) > 0).toList();
          final youAreOwedList =
          all.where((e) => (e['youAreOwed'] as double) > 0).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(children: [
                  Expanded(
                    child: _summaryCard(
                      context,
                      'What you owe',
                      totalYouOwe,
                      AppColors.primaryRed,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _summaryCard(
                      context,
                      'What you are owed',
                      totalYouAreOwed,
                      AppColors.successGreen,
                    ),
                  ),
                ]),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primaryRed,
                labelColor: AppColors.primaryRed,
                unselectedLabelColor: AppColors.secondaryGrey,
                tabs: const [
                  Tab(text: 'All Expenses'),
                  Tab(text: 'You Owe'),
                  Tab(text: 'You are Owed'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _expenseList(context, all),
                    _expenseList(context, youOweList),
                    _expenseList(context, youAreOwedList),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        child: const Icon(Icons.add),
        onPressed: () {
          if (_roomId == null || _userId == null || _userName == null) return;
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => AddExpenseSheet(
              roomId: _roomId!,
              currentUserId: _userId!,
              currentUserName: _userName!,
            ),
          );
        },
      ),
    );
  }

  Map<String, dynamic> _buildExpenseViewModel(
      String id,
      Map<String, dynamic> data,
      ) {
    final String desc = (data['description'] ?? 'Expense') as String;

    final num? totalNum = data['totalAmount'] as num?;
    final num? perShareNum = data['perShareAmount'] as num?;

    final double total = totalNum?.toDouble() ?? 0.0;
    final double perShare = perShareNum?.toDouble() ?? 0.0;

    final String paidByName =
    (data['paidByName'] ?? 'Someone') as String;
    final String paidByUserId =
    (data['paidByUserId'] ?? '') as String;

    final List<dynamic> participantsDyn =
    (data['participants'] as List<dynamic>? ?? []);
    final List<String> participants =
    participantsDyn.map((e) => e.toString()).toList();

    final Map<String, dynamic> statusMap =
    (data['statusByUser'] as Map<String, dynamic>? ?? {});

    String myStatus = 'unsettled';
    if (_userId != null && statusMap.containsKey(_userId)) {
      myStatus = statusMap[_userId] as String? ?? 'unsettled';
    }

    double youOwe = 0;
    double youAreOwed = 0;
    String statusText = '';
    double displayAmount = 0;

    if (_userId != null && perShare > 0) {
      if (_userId == paidByUserId) {
        // Current user is payer: sum shares of other unsettled participants
        double outstandingFromOthers = 0;
        for (final pId in participants) {
          if (pId == _userId) continue; // skip payer
          final String pStatus =
              statusMap[pId] as String? ?? 'unsettled';
          if (pStatus == 'unsettled') {
            outstandingFromOthers += perShare;
          }
        }
        if (outstandingFromOthers > 0) {
          youAreOwed = outstandingFromOthers;
          statusText = 'you are owed';
          displayAmount = outstandingFromOthers;
        }
      } else if (participants.contains(_userId)) {
        // Current user is participant
        if (myStatus == 'unsettled') {
          youOwe = perShare;
          statusText = 'you owe';
          displayAmount = perShare;
        }
      }
    }

    return {
      'id': id,
      'desc': desc,
      'total': total,
      'paidByName': paidByName,
      'status': statusText,
      'displayAmount': displayAmount,
      'youOwe': youOwe,
      'youAreOwed': youAreOwed,
      'myStatus': myStatus,
    };
  }

  Widget _summaryCard(
      BuildContext context, String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: AppDecorations.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.bodySmall(context)),
          const SizedBox(height: 4),
          Text(
            'Rs ${amount.toStringAsFixed(0)}',
            style: AppTextStyles.heading3(context)
                .copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _expenseList(
      BuildContext context, List<Map<String, dynamic>> expenses) {
    if (expenses.isEmpty) {
      return Center(
        child: Text(
          'No expenses recorded.',
          style: AppTextStyles.bodyMedium(context),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      itemBuilder: (_, i) {
        final e = expenses[i];
        final Color amountColor =
        e['status'] == 'you are owed'
            ? AppColors.successGreen
            : AppColors.primaryRed;

        final bool canMarkPaid =
            e['status'] == 'you owe' && e['myStatus'] == 'unsettled';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: AppDecorations.cardDecoration(context),
          child: ListTile(
            title: Text(
              e['desc'] as String,
              style: AppTextStyles.bodyMedium(context),
            ),
            subtitle: Text(
              'Paid by ${e['paidByName']} | Rs ${(e['total'] as double).toStringAsFixed(0)}',
              style: AppTextStyles.bodySmall(context),
            ),
            trailing: SizedBox(
              height: 48,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (e['status'] != '')
                    Text(
                      'Rs ${(e['displayAmount'] as double).toStringAsFixed(0)}',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: amountColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (canMarkPaid)
                    FittedBox(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _markAsPaid(e['id'] as String),
                        child: Text(
                          'Mark paid',
                          style: AppTextStyles.bodySmall(context).copyWith(
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
