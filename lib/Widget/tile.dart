
import 'package:flutter/material.dart';

class tile extends StatelessWidget {
  const tile(this.color,{super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: this.color,
      width: double.infinity,
      height:100, 
      child: null,
    );
  }
}