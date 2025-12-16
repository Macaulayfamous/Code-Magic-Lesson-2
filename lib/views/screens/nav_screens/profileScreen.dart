import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mac_store_app/provider/user_provider.dart';

class ProfileScreen extends ConsumerWidget {
  final String userId;

  const ProfileScreen({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // You can fetch the user data by userId from your provider or API
    final user = ref.read(userProvider); // Example: replace with actual fetch

    return Scaffold(
      appBar: AppBar(
        title: Text(
          user != null ? user.fullName : 'Profile',
          style: GoogleFonts.montserrat(),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
               
                    'https://cdn.pixabay.com/photo/2014/04/03/10/32/businessman-310819_1280.png',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              user != null ? user.fullName : 'User Name',
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              user != null ? user.state : 'State',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
            // Add more info: delivered orders, favorites, etc.
          ],
        ),
      ),
    );
  }
}
