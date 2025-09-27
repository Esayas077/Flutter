import 'package:flutter/material.dart';
import 'package:mini_delivery_tracker/user%20page/pages/delivery_details_page.dart';

class DeliveryListBuilder extends StatelessWidget {
  const DeliveryListBuilder({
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
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade100,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),

                      Row(
                        children: [
                          Icon(Icons.watch_later_outlined, size: 18, color: Colors.black87),
                          SizedBox(width: 2),
                          Text(dateAndTime, style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(itemDescription, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                      ? Row(mainAxisAlignment: MainAxisAlignment.end, children: [Text('Please wait!')])
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return UserDeliveryDetailsPage(deliveryId: id);
                                  },
                                ),
                              );
                            },
                            label: Row(
                              children: [
                                Text("View Details ", style: TextStyle(color: Colors.white)),
                                Icon(Icons.arrow_forward_ios, color: Colors.white),
                              ],
                            ),

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent.shade700,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
