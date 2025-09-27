import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:mini_delivery_tracker/staff%20page/pages/delivery_history_screen.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/staff_dashboard.dart';
import 'dart:convert';

class DeliveryDetailsPage extends StatefulWidget {
  const DeliveryDetailsPage({super.key, required this.deliveryId});
  final int deliveryId;

  @override
  State<DeliveryDetailsPage> createState() => _DeliveryDetailsPageState();
}

class _DeliveryDetailsPageState extends State<DeliveryDetailsPage> {
  List<SingleDelivery> singleDelivery = [];

  void showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  Future<void> fetchDelivery(int id) async {
    try {
      final response = await http.get(
        Uri.parse('https://backend-qd1p.onrender.com/delivery-detail/$id'),
      );

      if (response.statusCode == 200) {
        final dataList = json.decode(response.body);
        List data = dataList['data'];
        List<SingleDelivery> delivery =
            data.map((d) => SingleDelivery.fromJson(d)).toList();

        setState(() {
          singleDelivery = delivery;
        });
        //showErrorSnackbar(context, 'Loaded successfully!');
      } else {
        showErrorSnackbar(
          context,
          'Failed to load data: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (!mounted) return;
      showErrorSnackbar(context, 'Failed to load data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchDelivery(widget.deliveryId);
  }

  @override
  Widget build(BuildContext context) {
    String statusText = '';

    if (singleDelivery.isNotEmpty) {
      String status = singleDelivery[0].status;

      statusText = status == 'on the way' ? 'Pending' : 'Completed';
    } else {
      statusText = 'Unknown'; // or some fallback value
    }
    return Scaffold(
      backgroundColor: Color(0xFFF4F9FF),
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  Icons.all_inbox,
                  size: 24,
                  color: Colors.black,
                ), // Added icon
                SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      'Tracker',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return StaffDashboard();
                        },
                      ),
                    );
                  }, // Empty function - does nothing
                  icon: Icon(Icons.all_inbox, size: 20, color: Colors.blue),
                  label: Text(
                    'DASHBOARD',
                    style: TextStyle(color: Colors.blue, fontSize: 14),
                  ),
                ),
                SizedBox(width: 2),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return DeliveryTrackerScreen();
                        },
                      ),
                    );
                  }, // Empty function - does nothing
                  icon: Icon(
                    Icons.add_circle_outline_outlined,
                    size: 20,
                    color: Colors.blue,
                  ),
                  label: Text(
                    'History',
                    style: TextStyle(color: Colors.blue, fontSize: 14),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return DeliveryDetailsPage(deliveryId: widget.deliveryId);
                    },
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              icon: Icon(Icons.arrow_back, size: 16, color: Colors.black),
              label: Text(
                'Back',
                style: TextStyle(fontSize: 14, color: Colors.black),
              ),
            ),
            SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'ID: ${singleDelivery.isNotEmpty ? singleDelivery[0].id : "Loading..."}',
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.blueAccent,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 16),
                      Text(
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].status
                            : "Delivered",
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  _buildDetailRow(
                    icon: null,
                    label: 'Item Description',
                    value:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].itemDescription
                            : '',
                  ),
                  _buildDetailRow(
                    icon: Icons.location_on,
                    label: 'Destination',
                    value:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].destination
                            : '',
                  ),
                  _buildDetailRow(
                    icon: null,
                    label: 'Notes',
                    value:
                        singleDelivery.isNotEmpty ? singleDelivery[0].note : '',
                  ),
                  _buildDetailRow(
                    icon: Icons.person,
                    label: 'Requested By',
                    value:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].senderName
                            : '',
                  ),
                  _buildDetailRow(
                    icon: Icons.local_shipping_outlined,
                    label: 'Assigned To',
                    value:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].driverId
                            : '',
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Created On',
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.access_time_outlined,
                              size: 20,
                              color: Colors.black,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                singleDelivery.isNotEmpty
                                    ? singleDelivery[0].dateAndTime
                                    : '',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            if (statusText == 'Completed')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery Proof',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        singleDelivery[0].proofImage != null
                            ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                'https://backend-qd1p.onrender.com/uploads/${singleDelivery[0].proofImage!}', // adapt this to your actual image URL
                                fit: BoxFit.cover,
                              ),
                            )
                            : Center(
                              child: Text(
                                'No proof image available',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                  ),
                ],
              ),
            SizedBox(height: 20),
            Text(
              'Status Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildTimelineItem(
                    title: 'Request Created',
                    subtitle:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].dateAndTime
                            : '',
                    icon: Icons.access_time_outlined,
                    bgColor: Colors.amber,
                    statusText: 'Completed',
                  ),
                  _buildTimelineItem(
                    title: 'On The Way',
                    subtitle:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].dateAndTime
                            : '',
                    icon: Icons.local_shipping_outlined,
                    bgColor: Colors.blue,
                    statusText: statusText,
                  ),
                  _buildTimelineItem(
                    title: 'Delivered',
                    subtitle:
                        singleDelivery.isNotEmpty
                            ? singleDelivery[0].dateAndTime
                            : '',
                    icon: Icons.check_circle,
                    bgColor: Colors.green,
                    statusText: statusText,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData? icon,
    required String label,
    required String? value,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: Colors.black),
                SizedBox(width: 8),
              ],
              Expanded(child: Text(value!, style: TextStyle(fontSize: 16))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color bgColor,
    required String statusText,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.rectangle,
            ),
            child: Icon(icon, size: 20, color: Colors.black),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green, // Light green background
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: Colors.green[800], // Dark green text
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SingleDelivery {
  final String status;
  final int id;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;
  final String priority;
  final String driverId;
  final String senderName;
  final String? proofImage;

  SingleDelivery({
    required this.senderName,
    required this.status,
    required this.id,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
    required this.priority,
    required this.driverId,
    this.proofImage,
  });

  factory SingleDelivery.fromJson(Map<String, dynamic> json) {
    // String isoString = json['created_at'];
    String formatDateTime(String isoString) {
      final dateTime =
          DateTime.parse(isoString).toLocal(); // Convert to local timezone
      final formatter = DateFormat('MMM d, yyyy h:mma');
      return formatter.format(dateTime).toLowerCase(); // lowercase am/pm
    }

    print(json);

    return SingleDelivery(
      id: int.parse(json['id'].toString()),
      status: json['status'] ?? 'Unknown',
      itemDescription: json['package_info'] ?? 'No description',
      dateAndTime: formatDateTime(json['created_at']),
      destination: json['receiver_address'] ?? 'Unknown destination',
      note: json['delivery_note'] ?? '',
      priority: json['priority'].toString(),
      driverId: json['assigned_driver_id'].toString(),
      senderName: json['sender_name'] ?? 'Unknown',
      proofImage: json['proof_of_delivery'],
    );
  }
}
