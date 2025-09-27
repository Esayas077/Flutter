// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'dart:convert';

import 'package:mini_delivery_tracker/user%20page/pages/user_dashboard.dart';
import 'package:provider/provider.dart';

class DeliveryRequestPage extends StatefulWidget {
  const DeliveryRequestPage({super.key});

  @override
  State<DeliveryRequestPage> createState() => _DeliveryRequestScreenState();
}

class _DeliveryRequestScreenState extends State<DeliveryRequestPage> {
  final TextEditingController itemController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController priority = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Future<void> submitRequest() async {
    try {
      if (!_formKey.currentState!.validate()) {
        // If the form is not valid, don't proceed.
        return;
      }
      final url = Uri.parse(
        'https://backend-qd1p.onrender.com/create-delivery',
      ); // Replace with your real API endpoint
      final sendername =
          Provider.of<AuthProvider>(context, listen: false).sendername;

      final String package = itemController.text;
      final String receiver = destinationController.text;
      final String note = notesController.text;
      final String prior = priority.text.trim();

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "sender_name": sendername,
          "receiver_address": receiver,
          "package_info": package,
          "delivery_note": note,
          "priority": prior.isNotEmpty ? "High" : "Medium", // optional
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request submitted successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to submit request. Try again. ${response.body}',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred. Please try again later.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Delivery Tracker Label
              Row(
                children: [
                  Icon(
                    Icons.all_inbox,
                    size: MediaQuery.of(context).size.width > 600 ? 25 : 20,
                  ),
                  SizedBox(width: 2),
                  Column(
                    children: [
                      Text(
                        'Delivery',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize:
                              MediaQuery.of(context).size.width > 600 ? 20 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tracker',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize:
                              MediaQuery.of(context).size.width > 600 ? 20 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              Row(
                children: [
                  // Dashboard Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            MediaQuery.of(context).size.width > 600 ? 16 : 12,
                        vertical:
                            MediaQuery.of(context).size.width > 600 ? 12 : 10,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return UserDashboard();
                          },
                        ),
                      );
                    },

                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.all_inbox),
                        SizedBox(width: 6),
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            fontSize:
                                MediaQuery.of(context).size.width > 600
                                    ? 14
                                    : 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width > 600 ? 20 : 10,
                  ),
                  // New Request Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            MediaQuery.of(context).size.width > 600 ? 16 : 12,
                        vertical:
                            MediaQuery.of(context).size.width > 600 ? 12 : 10,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return DeliveryRequestPage();
                          },
                        ),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_circle_outline, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'New Request',
                          style: TextStyle(
                            fontSize:
                                MediaQuery.of(context).size.width > 600
                                    ? 14
                                    : 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header

            // Form Section
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //  Title Section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create Delivery',
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width >
                                                  600
                                              ? 20
                                              : 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    'Request',
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width >
                                                  600
                                              ? 20
                                              : 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),

                              Spacer(),
                              Container(
                                height:
                                    MediaQuery.of(context).size.width > 600
                                        ? 50
                                        : 30,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.black12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return UserDashboard();
                                        },
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.arrow_back,
                                    size:
                                        MediaQuery.of(context).size.width > 600
                                            ? 20
                                            : 16,
                                  ),
                                  label: Text(
                                    'Back',
                                    style: TextStyle(
                                      fontSize:
                                          MediaQuery.of(context).size.width >
                                                  600
                                              ? 16
                                              : 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Fill out the form to request a new delivery',
                        style: TextStyle(
                          fontSize:
                              MediaQuery.of(context).size.width > 600 ? 16 : 12,
                          color: Colors.black54,
                        ),
                      ),
                      SizedBox(height: 20),
                      Divider(height: 1, color: Colors.black12),
                      SizedBox(height: 20),
                      Row(
                        children: [
                          Icon(Icons.all_inbox),
                          SizedBox(width: 6),
                          Text(
                            'Delivery Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Item Description',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6),
                      TextField(
                        controller: itemController,
                        decoration: InputDecoration(
                          hintText: 'E.g., Contract documents, Office supplies',
                          hintStyle: TextStyle(color: Colors.black26),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Briefly describe what needs to be delivered',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      SizedBox(height: 15),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Destination',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6),
                      TextField(
                        controller: destinationController,
                        decoration: InputDecoration(
                          hintText: 'E.g., Marketing Department, 3rd Floor',
                          hintStyle: TextStyle(color: Colors.black26),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Specify where the item should be delivered',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      SizedBox(height: 20),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Additional Notes',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6),
                      TextField(
                        controller: notesController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText:
                              'E.g., Handle with care, Deliver before 2pm',
                          hintStyle: TextStyle(color: Colors.black26),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Priority',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: '(Opitional)',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8),

                      TextField(
                        controller: priority,
                        decoration: InputDecoration(
                          hintText: 'E.g., High, Medium',
                          hintStyle: TextStyle(color: Colors.black26),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Any special instructions for the delivery staff',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      SizedBox(height: 24),
                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                itemController.clear();
                                destinationController.clear();
                                notesController.clear();
                              },
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                side: BorderSide(color: Colors.grey),
                              ),
                              child: Text(
                                'Clear',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: submitRequest,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding: EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Text(
                                    'Submit Request',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  Icon(Icons.send),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
