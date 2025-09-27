import 'package:flutter/material.dart';
import 'package:mini_delivery_tracker/components/auth_provider.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/staff_dashboard.dart';
import 'package:mini_delivery_tracker/user%20page/pages/user_dashboard.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  int selectedTabIndex = 0; // 0 = Requester, 1 = Delivery Staff
  late TabController _tabController;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        selectedTabIndex = _tabController.index;
      });
    });
  }

  Future<void> _login() async {
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackbar("Email and password are required.");
      return;
    }

    bool isValidEmail(String email) {
      return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    }

    if (!isValidEmail(email)) {
      _showSnackbar("Please enter a valid email address.");
      return;
    }

    setState(() => _isLoading = true);
    /*
    #Teacher as you know we don't have public api i'm forced to use localhost:3000,
    #please teach us how senior developers overcome this problem

    #i've also tested on the web http://localhost:3000/api/login and http://10.0.2.2:3000/api/login on emulator*/
    try {
      final url = Uri.parse(
        "https://backend-qd1p.onrender.com/login",
      ); //replace this with real Api Key (Url)
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      setState(() => _isLoading = false);

      //in the future this part will be updated inorder to navigate into another page
      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          // final token = data['token'];
          final role = data['role'];
          final username = data['username'];
          final id = data['id'];
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );
          authProvider.login(username, id);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) {
                if (selectedTabIndex == 1 && role == 'staff') {
                  return StaffDashboard();
                } else if (selectedTabIndex == 0 && role == 'requester') {
                  return UserDashboard();
                } else {
                  return LoginPage();
                }
              },
            ),
          );
        } catch (e) {
          _showSnackbar("Login successful, but couldn't parse response.");
        }
      } else {
        _showSnackbar("Login failed: ${response.body}");
      }
    } catch (e) {
      _showSnackbar("Login failed: $e");
    }
  }

  //i've used it only for testing
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(seconds: 2)),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F8FA),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 380,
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
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      //logo
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(0xFFF5F8FA),
                        child: Icon(
                          Icons.all_inbox,
                          size: 48,
                          color: Colors.black45,
                        ),
                      ),
                      SizedBox(height: 12),

                      //logo text
                      Text(
                        'Mini Delivery Tracker',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),

                      // Role Tabs
                      TabBar(
                        dividerHeight: 0.5,
                        padding: EdgeInsets.symmetric(horizontal: 2),
                        dividerColor: Colors.black12,
                        controller: _tabController,
                        labelColor: Colors.blue.shade700,
                        labelPadding: EdgeInsets.symmetric(horizontal: 0),
                        unselectedLabelColor: Colors.grey,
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.all_inbox),
                                SizedBox(width: 4),
                                Text('Requester'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_shipping),
                                SizedBox(width: 6),
                                Expanded(child: Text('Delivery Staff')),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),

                      Text(
                        selectedTabIndex == 0
                            ? 'Login as a requester to create and track delivery requests.'
                            : 'Login as delivery staff to manage and update delivery tasks.',
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                        textAlign: TextAlign.start,
                      ),
                      SizedBox(height: 20),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Email
                          SizedBox(height: 16),
                          Text(
                            'Email',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 12),
                          TextField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              hintText:
                                  selectedTabIndex == 0
                                      ? 'requester@example.com'
                                      : 'staff@example.com',
                              hintStyle: TextStyle(color: Colors.black26),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black12),
                              ),
                              border: OutlineInputBorder(),
                            ),
                          ),

                          SizedBox(height: 12),
                          Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 12),
                          // Password
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: 'enter your password',
                              hintStyle: TextStyle(color: Colors.black26),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.black12),
                              ),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                              _isLoading
                                  ? null
                                  : () {
                                    _login();
                                    // setState(() {
                                    //   _emailController.clear();
                                    //   _passwordController.clear();
                                    // });
                                  },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                selectedTabIndex == 0
                                    ? Colors.blueAccent
                                    : Colors.greenAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),

                          child: Text(
                            selectedTabIndex == 0
                                ? 'Login as Requester'
                                : 'Login as Staff',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
