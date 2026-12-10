import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProblemReportsPage extends StatelessWidget {
  const ProblemReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Problem Reports')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('reports')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load reports.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final reports = snapshot.data!.docs;
          if (reports.isEmpty) {
            return const Center(child: Text('No reports yet.'));
          }

          return ListView.builder(
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final data = reports[index].data();
              final time = (data['createdAt'] as Timestamp?)?.toDate();

              return ListTile(
                leading: const Icon(Icons.report_problem_outlined),
                title: Text('${data['message']}'),
                subtitle: Text(
                  '${data['email']}\n${time?.toString().substring(0, 16) ?? ''}',
                ),
              );
            },
          );
        },
      ),
    );
  }
}