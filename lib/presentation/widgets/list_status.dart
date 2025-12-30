import 'package:flutter/material.dart';

class StatusListWidget extends StatefulWidget {
  const StatusListWidget({super.key});

  @override
  State<StatusListWidget> createState() => _StatusListWidgetState();
}

class _StatusListWidgetState extends State<StatusListWidget> {
  final String isPendingSelected = "pending";
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isPendingSelected == "pending"
                    ? Colors.white
                    : Colors.grey.shade200,
              ),
              child: Row(children: [const Text("Pending"), const Text(" 3")]),
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isPendingSelected == "approved"
                    ? Colors.white
                    : Colors.grey.shade200,
              ),
              child: Row(children: [const Text("Approved"), const Text(" 3")]),
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isPendingSelected == "rejected"
                    ? Colors.white
                    : Colors.grey.shade200,
              ),
              child: Row(children: [const Text("Rejected"), const Text(" 3")]),
            ),
          ),
        ],
      ),
    );
  }
}
