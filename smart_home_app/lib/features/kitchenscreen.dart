import 'package:flutter/material.dart';
import 'package:smart_home_app/features/room_detail_screen.dart';

/// Room details screen for the Kitchen.
class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoomDetailScreen(roomId: 'kitchen');
  }
}
