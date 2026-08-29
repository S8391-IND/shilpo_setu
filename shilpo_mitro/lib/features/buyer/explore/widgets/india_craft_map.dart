import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class IndiaCraftMap extends StatelessWidget {
  const IndiaCraftMap({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: creamWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: indigoDeep.withOpacity(0.2)),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 64, color: indigoDeep),
            SizedBox(height: 16),
            Text('Interactive Map Coming Soon', style: TextStyle(color: charcoal, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
