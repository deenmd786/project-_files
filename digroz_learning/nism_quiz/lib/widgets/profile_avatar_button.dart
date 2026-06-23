import 'package:flutter/material.dart';
import 'shimmer_box.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';

class ProfileAvatarButton extends StatelessWidget {
  final bool isLoading;
  final String? userEmail;
  final String photoUrl;
  final VoidCallback onProfileUpdated;

  const ProfileAvatarButton({
    Key? key,
    required this.isLoading,
    required this.userEmail,
    required this.photoUrl,
    required this.onProfileUpdated,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: ShimmerBox(shape: BoxShape.circle),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: () {
          final targetScreen = (userEmail == null || userEmail!.isEmpty) 
              ? const LoginScreen() 
              : const ProfileScreen();
              
          Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen))
              .then((_) => onProfileUpdated());
        },
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 2),
          ),
          child: CircleAvatar(
            backgroundColor: Colors.blue.shade50,
            backgroundImage: (photoUrl.isNotEmpty && userEmail != null) ? NetworkImage(photoUrl) : null,
            child: (photoUrl.isEmpty || userEmail == null) ? const Icon(Icons.person_rounded, color: Colors.blueAccent) : null,
          ),
        ),
      ),
    );
  }
}