import 'package:flutter/material.dart';

class BackgroundPicker extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String>? onSelected;

  const BackgroundPicker({
    super.key,
    this.selectedType = 'white',
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final backgrounds = [
      {
        'id': 'white',
        'name': 'হোয়াইট স্টুডিও',
        'nameEn': 'White Studio',
        'color': Colors.white,
        'borderColor': const Color(0xFFE2E8F0),
        'icon': Icons.crop_square_rounded,
      },
      {
        'id': 'kraft',
        'name': 'হেরিটেজ পেপার',
        'nameEn': 'Kraft Paper',
        'color': const Color(0xFFD2B48C),
        'borderColor': const Color(0xFFC49A6C),
        'icon': Icons.texture_rounded,
      },
      {
        'id': 'silk',
        'name': 'রয়েল সিল্ক',
        'nameEn': 'Royal Silk',
        'color': const Color(0xFFE9D5FF),
        'borderColor': const Color(0xFFC084FC),
        'icon': Icons.auto_awesome,
      },
      {
        'id': 'dark',
        'name': 'মডার্ন স্লেট',
        'nameEn': 'Luxury Slate',
        'color': const Color(0xFF1E293B),
        'borderColor': const Color(0xFF475569),
        'icon': Icons.dark_mode_outlined,
      },
    ];

    return SizedBox(
      height: 86,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: backgrounds.length,
        itemBuilder: (context, index) {
          final bg = backgrounds[index];
          final id = bg['id'] as String;
          final isSelected = selectedType == id;

          return GestureDetector(
            onTap: () {
              if (onSelected != null) {
                onSelected!(id);
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 14.0),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: bg['color'] as Color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFFEA580C) : (bg['borderColor'] as Color),
                        width: isSelected ? 3.5 : 1.5,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFFEA580C).withValues(alpha: 0.4),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : [
                              const BoxShadow(
                                color: Color(0x08000000),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ],
                    ),
                    child: Center(
                      child: Icon(
                        bg['icon'] as IconData,
                        size: 20,
                        color: id == 'dark' ? Colors.white70 : const Color(0xFF475569),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bg['nameEn'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? const Color(0xFFEA580C) : const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
