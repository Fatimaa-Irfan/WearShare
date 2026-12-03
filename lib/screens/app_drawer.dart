import 'package:flutter/material.dart';

import '../widgets/logo.dart';
import 'category_feed_screen.dart';

/* ============================================================
   DRAWER
============================================================ */

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF4EEE5),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(25),
              child: Logo(),
            ),
            const Divider(),
            DrawerItem(
              icon: Icons.swap_horiz,
              title: 'Swapping',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryFeedScreen(
                      title: 'Swapping',
                      type: 'swap',
                    ),
                  ),
                );
              },
            ),
            DrawerItem(
              icon: Icons.handshake_outlined,
              title: 'Borrow',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryFeedScreen(
                      title: 'Borrow',
                      type: 'borrow',
                    ),
                  ),
                );
              },
            ),
            DrawerItem(
              icon: Icons.volunteer_activism_outlined,
              title: 'Donations',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryFeedScreen(
                      title: 'Donations',
                      type: 'donate',
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.all(25),
              child: Text(
                'WearShare\nShare your style. Reduce waste.',
                style: TextStyle(color: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const DrawerItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}