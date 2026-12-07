import 'package:flutter/material.dart';
import 'package:smart_home_app/core/services/app_state.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,

      leading: Builder(
        builder: (context) => IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu, color: Colors.black),
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),

      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: AnimatedBuilder(
            animation: AppState.instance,
            builder: (context, _) => CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xff8EA28F),
              child: Text(
                AppState.instance.userInitials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
