import 'package:flutter/material.dart';
import 'package:smart_home_app/features/room_detail_screen.dart';

/// Room details screen for the Bedroom.
class BedroomScreen extends StatelessWidget {
  const BedroomScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoomDetailScreen(roomId: 'bedroom');
  }
}
