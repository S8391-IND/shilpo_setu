import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class VoiceMessageBubble extends StatelessWidget {
  final String duration;
  const VoiceMessageBubble({super.key, required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: indigoDeep.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(icon: const Icon(Icons.play_arrow, color: indigoDeep), onPressed: () {}),
          Container(
            width: 100,
            height: 20,
            color: Colors.grey[300], // Placeholder for waveform
          ),
          const SizedBox(width: 8),
          Text(duration, style: const TextStyle(color: charcoal, fontSize: 12)),
        ],
      ),
    );
  }
}
