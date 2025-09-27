import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/delivery_history_screen.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/staff_dashboard.dart';
import 'package:provider/provider.dart';

class MyDeliveries extends StatefulWidget {
  const MyDeliveries({super.key});

  @override
  State<MyDeliveries> createState() => _MyDeliveriesState();
}

class _MyDeliveriesState extends State<MyDeliveries> {
  List<Delivery> allDeliveries = [];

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

  Future<void> fetchDeliveries(int staffId) async {
    final response = await http.get(
      Uri.parse('https://backend-qd1p.onrender.com/staff-dashboard/$staffId'),
    );

    try {
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body); // This is a Map
        List data = decoded['data'];
        List<Delivery> deliveries =
            data.map((d) => Delivery.fromJson(d)).toList();

        setState(() {
          allDeliveries = deliveries;
        });
      }
    } catch (e) {
      if (!mounted) return;
      showErrorSnackbar(context, 'Failed to load data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final staffId = Provider.of<AuthProvider>(context, listen: false).id;
      fetchDeliveries(staffId!);
    });
  }

  List<Widget> buildDeliveryList(List<Delivery> deliveries) {
    String formatDateTime(String isoString) {
      final dateTime =
          DateTime.parse(isoString).toLocal(); // Convert to local timezone
      final formatter = DateFormat('MMM d, yyyy h:mma');
      return formatter.format(dateTime).toLowerCase(); // lowercase am/pm
    }

    return deliveries
        .map(
          (delivery) => DeliveryList(
            id: delivery.id,
            status: delivery.status,
            itemCount: 1,
            itemDescription: delivery.itemDescription,
            dateAndTime: formatDateTime(delivery.dateAndTime),
            destination: delivery.destination,
            note: delivery.note,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.all_inbox, color: Colors.blue),
            SizedBox(width: 8),
            Column(
              children: [
                Text('Delivery', style: TextStyle(color: Colors.black)),
                Text('Tracker', style: TextStyle(color: Colors.black)),
              ],
            ),
            Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.blue,
                backgroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width > 600 ? 16 : 12,
                  vertical: MediaQuery.of(context).size.width > 600 ? 12 : 10,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return StaffDashboard();
                    },
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.all_inbox, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Dashboard',
                    style: TextStyle(
                      fontSize:
                          MediaQuery.of(context).size.width > 600 ? 14 : 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return DeliveryTrackerScreen();
                    },
                  ),
                );
              },
              child: Row(
                children: [
                  Icon(Icons.history, color: Colors.blue),
                  SizedBox(width: 6),
                  Text('History'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: Column(
              children: [
                SizedBox(height: 10),

                if (allDeliveries.isNotEmpty)
                  ...buildDeliveryList(allDeliveries)
                else
                  Center(child: Text('No assigned deliveries found')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Delivery {
  final String status;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;
  final String priority;
  final int id;

  Delivery({
    required this.status,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
    required this.id,
    required this.priority,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: int.parse(json['id'].toString()),
      status: json['status'] ?? 'Unknown',
      itemDescription: json['package_info'] ?? 'No description',
      dateAndTime: json['created_at'] ?? 'Unknown date',
      destination: json['receiver_address'] ?? 'Unknown destination',
      note: json['delivery_note'] ?? '',
      priority: json['priority'] ?? 'Unknown',
    );
  }
}

class DeliveryList extends StatelessWidget {
  final int itemCount;
  final String status;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;
  final int id;

  const DeliveryList({
    super.key,
    required this.itemCount,
    required this.status,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          MediaQuery.of(context).size.width > 500
              ? MediaQuery.of(context).size.height * 0.32
              : MediaQuery.of(context).size.height * 0.25,
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return DeliveryCard(
            id: id,
            status: status,
            itemDescription: itemDescription,
            dateAndTime: dateAndTime,
            destination: destination,
            note: note,
          );
        },
      ),
    );
  }
}

class SingleDeliveryList extends StatelessWidget {
  const SingleDeliveryList({
    super.key,
    required this.status,
    required this.id,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
  });
  final int id;
  final String status;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          MediaQuery.of(context).size.width > 500
              ? MediaQuery.of(context).size.height * 0.3
              : MediaQuery.of(context).size.height * 0.25,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.0),
        child: DeliveryCard(
          id: id,
          status: status,
          itemDescription: itemDescription,
          dateAndTime: dateAndTime,
          destination: destination,
          note: note,
        ),
      ),
    );
  }
}

class DeliveryCard extends StatefulWidget {
  final int id;
  final String status;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;

  const DeliveryCard({
    super.key,
    required this.id,
    required this.status,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
  });

  @override
  State<DeliveryCard> createState() => _DeliveryCardState();
}

class _DeliveryCardState extends State<DeliveryCard> {
  final Map<String, String> statusMap = {
    "Pending": "pending",
    "On The Way": "on the way",
    "Delivered": "delivered",
  };

  late String selectedDisplayStatus;

  @override
  void initState() {
    super.initState();
    // Match backend status to display key
    selectedDisplayStatus =
        statusMap.entries
            .firstWhere(
              (entry) => entry.value == widget.status.toLowerCase(),
              orElse: () => MapEntry("Pending", "pending"),
            )
            .key;
  }

  Future<void> updateStatus(String displayStatus) async {
    final newStatus = statusMap[displayStatus]!;
    final url = Uri.parse(
      "https://backend-qd1p.onrender.com/update-delivery-status/${widget.id}",
    );

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': newStatus}),
      );
      final message =
          response.statusCode == 200
              ? 'Status updated!'
              : 'Failed to update status';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error occurred: $e')));
    }
  }

  Future<void> uploadProof() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null) return;

    final fileBytes = result.files.first.bytes;
    final fileName = result.files.first.name;
    if (fileBytes == null) return;

    final uri = Uri.parse(
      'https://backend-qd1p.onrender.com/upload-proof/${widget.id}',
    );
    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        http.MultipartFile.fromBytes('proof', fileBytes, filename: fileName),
      );

    try {
      final response = await request.send();
      final message =
          response.statusCode == 200
              ? 'Proof uploaded successfully!'
              : 'Failed to upload: ${response.statusCode}';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error occurred: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.0),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status & Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.shade100,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  selectedDisplayStatus,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.watch_later_outlined, size: 18),
                  SizedBox(width: 2),
                  Text(
                    widget.dateAndTime,
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            widget.itemDescription,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18),
              Text(widget.destination, style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 8),
          Text(widget.note, style: TextStyle(fontSize: 12)),
          SizedBox(height: 8),
          // Status Dropdown + Proof Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MediaQuery.of(context).size.width > 600
                  ? Row(
                    children: [
                      Text("Change status "),
                      SizedBox(width: 6),
                      DropdownButton<String>(
                        value: selectedDisplayStatus,
                        items:
                            statusMap.keys
                                .map(
                                  (display) => DropdownMenuItem(
                                    value: display,
                                    child: Text(display),
                                  ),
                                )
                                .toList(),
                        onChanged: (newDisplay) {
                          if (newDisplay != null &&
                              newDisplay != selectedDisplayStatus) {
                            setState(() => selectedDisplayStatus = newDisplay);
                            updateStatus(newDisplay);
                          }
                        },
                      ),
                    ],
                  )
                  : Column(
                    children: [
                      Text("Change status "),
                      SizedBox(width: 6),
                      DropdownButton<String>(
                        value: selectedDisplayStatus,
                        items:
                            statusMap.keys
                                .map(
                                  (display) => DropdownMenuItem(
                                    value: display,
                                    child: Text(display),
                                  ),
                                )
                                .toList(),
                        onChanged: (newDisplay) {
                          if (newDisplay != null &&
                              newDisplay != selectedDisplayStatus) {
                            setState(() => selectedDisplayStatus = newDisplay);
                            updateStatus(newDisplay);
                          }
                        },
                      ),
                    ],
                  ),
              ElevatedButton.icon(
                onPressed: uploadProof,
                label: Text(
                  "Upload Proof of Delivery",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  backgroundColor: Colors.greenAccent.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
