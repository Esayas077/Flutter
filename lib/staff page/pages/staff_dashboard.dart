import 'package:flutter/material.dart';
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/delivery_history_screen.dart';
import 'package:mini_delivery_tracker/staff page/components/delivery_list.dart';
import 'package:mini_delivery_tracker/staff page/components/priority_list.dart';
import 'package:mini_delivery_tracker/staff page/components/status_card.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mini_delivery_tracker/staff page/pages/my_deliveries.dart';
import 'package:provider/provider.dart';

class StaffDashboard extends StatefulWidget {
  final int? id;
  const StaffDashboard({super.key, this.id});

  @override
  State<StaffDashboard> createState() => _DashboardState();
}

class _DashboardState extends State<StaffDashboard>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0;
  // 0 = Requester, 1 = Delivery Staff
  late TabController _tabController;

  List<Delivery> allDeliveries = [];
  List<Delivery> pendingDeliveries = [];
  List<Delivery> onTheWayDeliveries = [];
  List<Delivery> highPriorityDeliveries = [];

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

  Future<void> fetchDeliveries(int? staffId) async {
    try {
      final response = await http.get(
        Uri.parse('https://backend-qd1p.onrender.com/staff-dashboard/$staffId'),
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body); // This is a Map
        List data = decoded['data']; // Now this is the List you need

        List<Delivery> deliveries =
            data.map((d) => Delivery.fromJson(d)).toList();

        setState(() {
          allDeliveries = deliveries;
          pendingDeliveries =
              deliveries
                  .where((d) => d.status.toLowerCase() == "pending")
                  .toList();
          onTheWayDeliveries =
              deliveries
                  .where((d) => d.status.toLowerCase() == "on the way")
                  .toList();
          highPriorityDeliveries =
              deliveries.where((d) => d.priority == "High").toList();
        });
      } else {
        if (!mounted) return;
        showErrorSnackbar(context, 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      showErrorSnackbar(context, 'Failed to load data: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        selectedTabIndex = _tabController.index;
      });
    });
    final staffId = Provider.of<AuthProvider>(context, listen: false).id;
    fetchDeliveries(staffId);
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
          (delivery) => DeliveryListBuilder(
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

  List<Widget> buildPriorityList(List<Delivery> deliveries) {
    String formatDateTime(String isoString) {
      final dateTime =
          DateTime.parse(isoString).toLocal(); // Convert to local timezone
      final formatter = DateFormat('MMM d, yyyy h:mma');
      return formatter.format(dateTime).toLowerCase(); // lowercase am/pm
    }

    return deliveries
        .map(
          (delivery) => PriorityList(
            id: delivery.id,
            status: delivery.status,
            itemCount: 1,
            itemDescription: delivery.itemDescription,
            dateAndTime: formatDateTime(delivery.dateAndTime),
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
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
                      return MyDeliveries();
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
                    'My Deliveries',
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
                Navigator.push(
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
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Text(
                  "Staff Dashboard",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text("Welcome back, Sarah Johnson"),
                SizedBox(height: 12),
              ],
            ),

            SizedBox(height: 20),
            MediaQuery.of(context).size.width > 600
                ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatusCard(
                      icon: Icons.access_time,
                      label: "Pending",
                      count: pendingDeliveries.length,
                      color: Colors.orange,
                    ),
                    StatusCard(
                      icon: Icons.local_shipping_outlined,
                      label: "On The Way",
                      count: onTheWayDeliveries.length,
                      color: Colors.blue,
                    ),
                    StatusCard(
                      icon: Icons.check_circle_outline,
                      label: "Completed",
                      count:
                          allDeliveries
                              .where(
                                (d) => d.status.toLowerCase() == "delivered",
                              )
                              .length,
                      color: Colors.green,
                    ),
                  ],
                )
                : Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusCard(
                          icon: Icons.access_time,
                          label: "Pending",
                          count: pendingDeliveries.length,
                          color: Colors.orange,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusCard(
                          icon: Icons.local_shipping_outlined,
                          label: "On The Way",
                          count: onTheWayDeliveries.length,
                          color: Colors.blue,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusCard(
                          icon: Icons.check_circle_outline,
                          label: "Completed",
                          count:
                              allDeliveries
                                  .where(
                                    (d) =>
                                        d.status.toLowerCase() == "delivered",
                                  )
                                  .length,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
            SizedBox(height: 30),
            Container(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Your Delivery Requests",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  TabBar(
                    dividerHeight: 0.5,
                    dividerColor: Colors.black12,
                    labelPadding: EdgeInsets.symmetric(horizontal: 0),
                    controller: _tabController,
                    labelColor: Colors.blue.shade700,
                    unselectedLabelColor: Colors.black87,
                    indicator: BoxDecoration(
                      border: Border.all(color: Colors.black12),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                    ),
                    tabs: [
                      Tab(
                        child: Row(
                          children: [
                            SizedBox(width: 6),
                            Icon(Icons.all_inbox),
                            SizedBox(width: 6),
                            Text('All', style: TextStyle(fontSize: 12)),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                '${allDeliveries.length}',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          children: [
                            Icon(Icons.watch_later_outlined),
                            SizedBox(width: 6),
                            Text('Pending', style: TextStyle(fontSize: 12)),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.orange.shade100,
                              child: Text(
                                '${pendingDeliveries.length}',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          children: [
                            Icon(Icons.local_gas_station),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'On the way',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                '${onTheWayDeliveries.length}',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  if (selectedTabIndex == 0)
                    ...buildDeliveryList(allDeliveries),
                  if (allDeliveries.isEmpty)
                    Center(child: Text("No tasks found")),
                  if (selectedTabIndex == 1)
                    ...buildDeliveryList(pendingDeliveries),
                  if (pendingDeliveries.isEmpty)
                    Center(child: Text("No pending tasks found")),
                  if (selectedTabIndex == 2)
                    ...buildDeliveryList(onTheWayDeliveries),
                  if (onTheWayDeliveries.isEmpty)
                    Center(child: Text("No on the way tasks found")),
                ],
              ),
            ),
            SizedBox(height: 10),
            Container(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Priority Tasks",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "These deliveries need your attention first",
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 12),
                  Divider(),
                  SizedBox(height: 12),
                  Text(
                    "High Priority",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  if (highPriorityDeliveries.isNotEmpty)
                    ...buildPriorityList(highPriorityDeliveries),
                  if (highPriorityDeliveries.isEmpty)
                    Center(child: Text("No priority tasks found")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Delivery {
  final int id;
  final String status;
  final String itemDescription;
  final String dateAndTime;
  final String destination;
  final String note;
  final String priority;

  Delivery({
    required this.id,
    required this.status,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
    required this.priority,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json['id'] ?? 'Unknown',
      status: json['status'] ?? 'Unknown',
      itemDescription: json['package_info'] ?? 'No description',
      dateAndTime: json['created_at'] ?? 'Unknown date',
      destination: json['receiver_address'] ?? 'Unknown destination',
      note: json['delivery_note'] ?? '',
      priority: json['priority'] ?? 'Unknown',
    );
  }
}
