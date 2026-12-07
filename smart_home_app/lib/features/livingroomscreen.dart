import 'package:flutter/material.dart';
import 'package:smart_home_app/features/room_detail_screen.dart';

/// Room details screen for the Living Room.
class LivingRoomScreen extends StatelessWidget {
  const LivingRoomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoomDetailScreen(roomId: 'living_room');
  }
}
