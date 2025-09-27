import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'dart:convert';
import 'package:mini_delivery_tracker/user page/components/constant.dart';
import 'package:mini_delivery_tracker/user page/components/delivery_list.dart';
import 'package:mini_delivery_tracker/user page/components/status_card.dart';
import 'package:mini_delivery_tracker/user%20page/pages/delivery_history_screen.dart';
import 'package:mini_delivery_tracker/user%20page/pages/delivery_request_page.dart';
import 'package:provider/provider.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _DashboardState();
}

class _DashboardState extends State<UserDashboard>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0;
  // 0 = Requester, 1 = Delivery Staff
  late TabController _tabController;

  List<Delivery> allDeliveries = [];
  List<Delivery> pendingDeliveries = [];
  List<Delivery> onTheWayDeliveries = [];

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

  Future<void> fetchDeliveries(String? senderName) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://backend-qd1p.onrender.com/delivery-history/$senderName',
        ),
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
    final sendername =
        Provider.of<AuthProvider>(context, listen: false).sendername;
    fetchDeliveries(sendername);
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
            Text('Delivery Tracker', style: TextStyle(color: Colors.black)),
            Spacer(),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return UserDeliveryTrackerScreen();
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text(
                      "Requester",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Dashboard",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text("Welcome back, John Smith"),
                    SizedBox(height: 12),
                  ],
                ),
                ElevatedButton.icon(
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
                  icon: Icon(Icons.add_circle_outline, color: Colors.white),
                  label: Text(
                    "New Delivery Request",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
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
                            Text('All', style: kTabBarTextStyle),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                '${allDeliveries.length}',
                                style: kTabBarTextStyle,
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
                            Text('Pending', style: kTabBarTextStyle),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.orange.shade100,
                              child: Text(
                                '${pendingDeliveries.length}',
                                style: kTabBarTextStyle,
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
                                style: kTabBarTextStyle,
                              ),
                            ),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                '${onTheWayDeliveries.length}',
                                style: kTabBarTextStyle,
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

  Delivery({
    required this.id,
    required this.status,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json['id'] ?? 'Unknown',
      status: json['status'] ?? 'Unknown',
      itemDescription: json['package_info'] ?? 'No description',
      dateAndTime: json['created_at'] ?? 'Unknown date',
      destination: json['receiver_address'] ?? 'Unknown destination',
      note: json['delivery_note'] ?? '',
    );
  }
}
