import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class SharePlanScreen extends StatelessWidget {
  final String planId;
  const SharePlanScreen({Key? key, required this.planId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shareText = 'Check out this plan: https://halaph.app/plan?planId=$planId';
    return Scaffold(
      appBar: AppBar(title: const Text('Share Plan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Share your plan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 12),
            Text('Plan ID: $planId', style: TextStyle(color: Colors.grey[700])),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Share.share(shareText);
              },
              icon: Icon(Icons.share),
              label: Text('Share Link'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}
