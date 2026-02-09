import 'dart:convert';
import 'package:bringessesellerapp/config/constant/sharedpreference_helper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool isConfirmed = false;
  final TextEditingController reasonController = TextEditingController();
  bool isLoading = false;
  late SharedPreferenceHelper sharedPreferenceHelper;

  @override
  void initState() {
    super.initState();
    sharedPreferenceHelper = SharedPreferenceHelper();
    sharedPreferenceHelper.init();
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  /// HTTP DELETE request to delete the account
  Future<bool> deleteAccountApi({required String userId, String? reason}) async {
    final url = Uri.parse('https://www.bringesse.com:3003/admin/seller/delete/$userId');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          // 'Authorization': 'Bearer YOUR_AUTH_TOKEN', // uncomment if needed
        },
        body: jsonEncode({'reason': reason ?? ''}), // optional
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print('Failed to delete account: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }

  /// Handles the delete button press
  Future<void> _deleteAccount() async {
    final sellerId = sharedPreferenceHelper.getSellerId;

    if (sellerId == 'err' || sellerId.isEmpty) return;

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Account Deletion"),
        content: const Text(
          "Do you really want to delete your account? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);

    final success = await deleteAccountApi(
      userId: sellerId,
      reason: reasonController.text,
    );

    setState(() => isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account deleted successfully")),
      );
      // Navigate to login screen
      context.push('/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete account")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delete Account"),
       
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Are you sure you want to delete your account?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  "This action is permanent and will remove:",
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text("• Your profile information"),
                const Text("• Saved data & preferences"),
                const SizedBox(height: 20),

                // Optional reason
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Reason for deleting account (optional)",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Confirmation checkbox
                Row(
                  children: [
                    Checkbox(
                      value: isConfirmed,
                      onChanged: (value) {
                        setState(() {
                          isConfirmed = value ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Text(
                        "I understand that this action cannot be undone.",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Loading overlay
          if (isLoading)
            Container(
              color: Colors.black38,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: ElevatedButton(
          onPressed: isConfirmed && !isLoading ? _deleteAccount : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            "Delete My Account",
            style: TextStyle(
              fontSize: 16,
              color: isConfirmed && !isLoading ? Colors.white : Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
