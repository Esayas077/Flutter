import 'package:flutter/material.dart';
import 'package:mini_delivery_tracker/staff%20page/pages/delivery_details_page.dart';

class PriorityList extends StatelessWidget {
  const PriorityList({
    super.key,
    required this.itemCount,
    required this.dateAndTime,
    required this.id,
    required this.status,
    required this.itemDescription,
  });
  final int itemCount;
  final int id;
  final String dateAndTime;
  final String status;
  final String itemDescription;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          MediaQuery.of(context).size.width > 500
              ? MediaQuery.of(context).size.height * 0.16
              : MediaQuery.of(context).size.height * 0.13,
      child: ListView.builder(
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.all_inbox, size: 18),
                      SizedBox(width: 12),
                      Column(
                        children: [
                          Text(itemDescription),
                          Text(dateAndTime, style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                      SizedBox(width: 12),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade100,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),

                  Row(
                    children: [
                      Spacer(),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return DeliveryDetailsPage(deliveryId: id);
                              },
                            ),
                          );
                        },
                        label: Row(
                          children: [
                            Text("View details", style: TextStyle(color: Colors.white)),
                            Icon(Icons.arrow_forward_ios, color: Colors.white),
                          ],
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent.shade700,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.width > 600 ? 16 : 12,
                            vertical: MediaQuery.of(context).size.width > 600 ? 12 : 10,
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
