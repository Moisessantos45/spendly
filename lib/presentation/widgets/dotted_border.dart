import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

class DottedBorderWidget extends StatelessWidget {
  final VoidCallback onTap;
  const DottedBorderWidget({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        options: RectDottedBorderOptions(
          dashPattern: [7, 5],
          strokeWidth: 1,
          padding: EdgeInsets.all(5),
        ),
        child: SizedBox(
          width: double.infinity,
          height: width * 0.09,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon(Icons.cloud_upload, size: 40, color: Colors.grey),
              // SizedBox(height: 5),
              Text(
                'Haz clic para subir imagen',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
