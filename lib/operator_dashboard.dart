
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'main.dart';

class OperatorDashboard extends StatefulWidget {
  final int operatorId;

  const OperatorDashboard({
    super.key,
    required this.operatorId,
  });

  @override
  State<OperatorDashboard> createState() =>
      _OperatorDashboardState();
}

class _OperatorDashboardState extends State<OperatorDashboard> {
  late Future<Map<String, dynamic>> submissionsFuture;
  bool isReviewing = false;

  @override
  void initState() {
    super.initState();
    loadSubmissions();
  }

  void loadSubmissions() {
    submissionsFuture = ApiService.getAllSubmissions();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> reviewSubmission(
  int submissionId,
  String action,
) async {
  String notes = '';

  final resultNotes = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(
          action == 'approved'
              ? 'Approve Submission'
              : 'Reject Submission',
        ),
        content: TextField(
          decoration: const InputDecoration(
            labelText: 'Notes (optional)',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            notes = value;
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(notes.trim());
            },
            child: const Text('CONFIRM'),
          ),
        ],
      );
    },
  );

  if (resultNotes == null || !mounted) return;

  setState(() {
    isReviewing = true;
  });

  try {
    final result = await ApiService.reviewSubmission(
      submissionId,
      action,
      resultNotes,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['message'] ?? 'Review completed',
        ),
      ),
    );

    setState(() {
      loadSubmissions();
    });
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  } finally {
    if (mounted) {
      setState(() {
        isReviewing = false;
      });
    }
  }
}

 void logout() {
  ApiService.authToken = null;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => const LoginScreen(),
    ),
    (route) => false,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Operator Dashboard'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                loadSubmissions();
              });
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: submissionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Failed to load submissions'),
            );
          }

          final data = snapshot.data ?? {};
          final submissions =
              data['submissions'] as List? ?? [];

          if (submissions.isEmpty) {
            return const Center(
              child: Text('No submissions available'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(
                submissions[index],
              );

              final id = int.parse(item['id'].toString());
              final status =
                  item['status']?.toString() ?? 'pending';

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['user_name']?.toString() ??
                            'Unknown User',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Email: ${item['email'] ?? '-'}'),
                      Text('Category: ${item['category'] ?? '-'}'),
                      Text('Quantity: ${item['quantity_kg']} KG'),
                      Text('Points: ${item['points_awarded'] ?? 0}'),
                      Text('Date: ${item['submitted_at'] ?? '-'}'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Text('Status: '),
                          Text(
                            status.toUpperCase(),
                            style: TextStyle(
                              color: getStatusColor(status),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (status == 'pending') ...[
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isReviewing
                                    ? null
                                    : () => reviewSubmission(
                                          id,
                                          'approved',
                                        ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('APPROVE'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isReviewing
                                    ? null
                                    : () => reviewSubmission(
                                          id,
                                          'rejected',
                                        ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('REJECT'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
