import 'package:flutter/material.dart';

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  BigButton(this.label, this.onPressed);
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(minimumSize: Size(double.infinity, 56)),
      onPressed: onPressed,
      child: Text(label, style: TextStyle(fontSize: 18)),
    );
  }
}
