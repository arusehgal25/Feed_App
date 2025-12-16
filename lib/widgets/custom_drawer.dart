import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../screens/add_feed_screen.dart';

class CustomDrawer extends StatelessWidget {
  final Function(int) onInternalNavigation;

  const CustomDrawer({super.key, required this.onInternalNavigation});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final firestoreService = Provider.of<FirestoreService>(
      context,
      listen: false,
    );
    final user = FirebaseAuth.instance.currentUser;

    // Teal color approximation from the image
    const Color headerColor = Color(0xFF1ABC9C);

    return Drawer(
      child: FutureBuilder<String?>(
        future: firestoreService.getUserRole(user?.uid ?? ''),
        builder: (context, snapshot) {
          final role = snapshot.data;

          return Column(
            children: [
              // Custom Header with Curve
              ClipPath(
                clipper: WaveClipper(),
                child: Container(
                  height: 220,
                  width: double.infinity,
                  color: headerColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Avatar
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: user?.photoURL != null
                            ? CircleAvatar(
                                backgroundImage: NetworkImage(user!.photoURL!),
                                radius: 35,
                              )
                            : const Icon(
                                Icons.person,
                                size: 40,
                                color: headerColor,
                              ),
                      ),
                      const SizedBox(height: 15),
                      // Name
                      Text(
                        user?.displayName ?? 'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Role
                      if (role != null)
                        Text(
                          'Role: $role',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Menu Items
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.home),
                      title: const Text('Home'),
                      onTap: () {
                        onInternalNavigation(0);
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.rss_feed),
                      title: const Text('Feeds'),
                      onTap: () {
                        onInternalNavigation(0);
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Profile'),
                      onTap: () {
                        onInternalNavigation(1);
                        Navigator.pop(context);
                      },
                    ),
                    const Divider(),
                    if (role == 'admin')
                      ListTile(
                        leading: const Icon(
                          Icons.add_circle,
                          color: Colors.orange,
                        ),
                        title: const Text('Add Feed (Admin)'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddFeedScreen(),
                            ),
                          );
                        },
                      ),
                    ListTile(
                      leading: const Icon(Icons.logout_outlined),
                      title: const Text('Logout'),
                      onTap: () async {
                        Navigator.pop(context);
                        await authService.signOut();
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 40); // Start at bottom-left, slightly up

    // Smooth convex curve
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 20,
      size.width,
      size.height - 60,
    );

    path.lineTo(size.width, 0); // Top Right
    path.lineTo(0, 0); // Top Left
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
