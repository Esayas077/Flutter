import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'package:mini_delivery_tracker/user%20page/pages/delivery_details_page.dart';
import 'package:mini_delivery_tracker/user%20page/pages/delivery_request_page.dart';
import 'package:mini_delivery_tracker/user%20page/pages/user_dashboard.dart';
import 'package:provider/provider.dart';

class UserDeliveryTrackerScreen extends StatefulWidget {
  const UserDeliveryTrackerScreen({super.key});

  @override
  State<UserDeliveryTrackerScreen> createState() =>
      _DeliveryTrackerScreenState();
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

class _DeliveryTrackerScreenState extends State<UserDeliveryTrackerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  DateTime? _selectedDate;
  // int? _selectedTab; // null = default view, 0 = Dashboard, 1 = New Request
  bool isLoaded = false;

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
          isLoaded = true;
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

  // Build filtered list before UI

  @override
  Widget build(BuildContext context) {
    List<Delivery> filteredDeliveries =
        allDeliveries.where((delivery) {
          final matchesSearch =
              _searchController.text.isEmpty ||
              delivery.itemDescription.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              ) ||
              delivery.destination.toLowerCase().contains(
                _searchController.text.toLowerCase(),
              );

          final matchesStatus =
              _selectedFilter == 'All' ||
              delivery.status.toLowerCase() == _selectedFilter.toLowerCase();

          final matchesDate =
              _selectedDate == null ||
              DateFormat(
                    'yyyy-MM-dd',
                  ).format(DateTime.parse(delivery.dateAndTime)) ==
                  DateFormat('yyyy-MM-dd').format(_selectedDate!);

          return matchesSearch && matchesStatus && matchesDate;
        }).toList();
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Container(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.all_inbox,
                    size: 24,
                    color: Colors.black,
                  ), // Added icon
                  SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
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

              // Right side - Buttons with equal spacing
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return UserDashboard();
                          },
                        ),
                      );
                    }, // Empty function - does nothing
                    style: TextButton.styleFrom(foregroundColor: Colors.blue),
                    icon: Icon(Icons.all_inbox, size: 20),
                    label: Text('DASHBOARD', style: TextStyle(fontSize: 14)),
                  ),
                  SizedBox(width: 10),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return DeliveryRequestPage();
                          },
                        ),
                      );
                    }, // Empty function - does nothing
                    style: TextButton.styleFrom(foregroundColor: Colors.blue),
                    icon: Icon(Icons.add_circle_outline_outlined, size: 20),
                    label: Text('NEW REQUEST', style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery History',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'View and search your past\n delivery requests',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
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
                        Icon(Icons.list_alt, size: 16),
                        Text(
                          '${filteredDeliveries.length} Records',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Search and Filter Section
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5),
                ],
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Search & Filter',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by item or destination',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                    onSubmitted: (value) {
                      setState(() {}); // this refreshes UI on Enter
                    },
                  ),
                  SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedFilter == 'All' ? null : _selectedFilter,
                    hint: Row(
                      children: [
                        Icon(Icons.filter_alt_outlined, size: 20),
                        SizedBox(width: 8),
                        Text('Filter by status'),
                      ],
                    ),
                    items: [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(
                        value: 'pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'delivered',
                        child: Text('Delivered'),
                      ),
                      DropdownMenuItem(
                        value: 'on The Way',
                        child: Text('On The Way'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedFilter = value ?? 'All';
                      });
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText:
                          _selectedDate == null
                              ? 'mm/dd/yyyy'
                              : '${_selectedDate!.month}/${_selectedDate!.day}/${_selectedDate!.year}',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (date != null) setState(() => _selectedDate = date);
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            // Delivery Items
            if (isLoaded && filteredDeliveries.isNotEmpty)
              ...buildDeliveryList(filteredDeliveries)
            else if (isLoaded)
              Center(child: Text("No deliveries match your search"))
            else
              Center(child: CircularProgressIndicator()),

            if (isLoaded == false) Center(child: Text("No tasks found")),
          ],
        ),
      ),
    );
  }
}

class DeliveryList extends StatelessWidget {
  const DeliveryList({
    super.key,
    required this.id,
    required this.status,
    required this.itemCount,
    required this.itemDescription,
    required this.dateAndTime,
    required this.destination,
    required this.note,
  });
  final int itemCount;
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
              : MediaQuery.of(context).size.height * 0.23,
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade100,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          Icon(
                            Icons.watch_later_outlined,
                            size: 18,
                            color: Colors.black87,
                          ),
                          SizedBox(width: 2),
                          Text(
                            dateAndTime,
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    itemDescription,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 18),
                      Text(destination, style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(note, style: TextStyle(fontSize: 12)),
                  SizedBox(height: 8),
                  status == 'Pending'
                      ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [Text('Please wait!')],
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return UserDeliveryDetailsPage(
                                      deliveryId: id,
                                    );
                                  },
                                ),
                              );
                            },
                            label: Row(
                              children: [
                                Text(
                                  "View Details ",
                                  style: TextStyle(color: Colors.white),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                ),
                              ],
                            ),

                            style: ElevatedButton.styleFrom(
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
            ),
          );
        },
      ),
    );
  }
}
