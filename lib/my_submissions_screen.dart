
import 'package:flutter/material.dart';
import 'services/api_service.dart';

class MySubmissionsScreen extends StatefulWidget {
  final int userId;

  const MySubmissionsScreen({
    super.key,
    required this.userId,
  });

  @override
  State<MySubmissionsScreen> createState() =>
      _MySubmissionsScreenState();
}

class _MySubmissionsScreenState
    extends State<MySubmissionsScreen> {
  late Future<Map<String, dynamic>> submissionsFuture;

  @override
  void initState() {
    super.initState();
    submissionsFuture =
        ApiService.getMySubmissions(widget.userId);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Submissions'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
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
              child: Text('No submissions yet'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: submissions.length,
            itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(
                submissions[index],
              );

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
                        item['category']?.toString() ?? '',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Quantity: ${item['quantity_kg']} KG',
                      ),
                      Text(
                        'Date: ${item['submitted_at']}',
                      ),
                      Text(
                        'Points: ${item['points_awarded'] ?? 0}',
                      ),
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
