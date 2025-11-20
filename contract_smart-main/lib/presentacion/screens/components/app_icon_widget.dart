import 'package:flutter/material.dart';
class AppIconWidget extends StatelessWidget {
  const AppIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 40,
      backgroundColor: Colors.white,
      child: ClipOval(
        child: Image.asset(
          'assets/icon/inmobilsearch.jpg',
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.home, size: 50, color: Colors.green);
          },
        ),
      ),
    );
  }
}
