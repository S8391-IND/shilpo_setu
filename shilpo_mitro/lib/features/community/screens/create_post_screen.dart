import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class CreatePostScreen extends StatelessWidget {
  const CreatePostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      appBar: AppBar(
        title: const Text('Create Post', style: TextStyle(color: Colors.white)),
        backgroundColor: saffronGold,
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Post Type', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'General', child: Text('General')),
                DropdownMenuItem(value: 'Success Story', child: Text('Success Story 🌟')),
                DropdownMenuItem(value: 'Tip', child: Text('Tip 💡')),
              ],
              onChanged: (val) {},
            ),
            const SizedBox(height: 20),
            const TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Share your thoughts, craft progress, or ask a question...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                IconButton(icon: const Icon(Icons.image, color: indigoDeep), onPressed: () {}),
                IconButton(icon: const Icon(Icons.mic, color: terracotta), onPressed: () {}),
              ],
            )
          ],
        ),
      ),
    );
  }
}
