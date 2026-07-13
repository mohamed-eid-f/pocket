import 'package:flutter/material.dart';
import 'package:pocket/data/models/category_model.dart';

class HorizontalChipsWidget extends StatefulWidget {
  final List<CategoryModel> items; // قائمة العناصر القادمة من قاعدة البيانات
  final Function(String) onSelected; // دالة تُستدعى عند اختيار عنصر

  const HorizontalChipsWidget({
    super.key,
    required this.items,
    required this.onSelected,
  });

  @override
  State<HorizontalChipsWidget> createState() => _HorizontalChipsWidgetState();
}

class _HorizontalChipsWidgetState extends State<HorizontalChipsWidget> {
  // تتبع الفهرس (Index) للعنصر المحدد، الافتراضي هو أول عنصر
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // إذا كانت القائمة فارغة من قاعدة البيانات
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 50.0, // تحديد ارتفاع مناسب للـ Chips
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // جعل التمرير أفقيًا
        itemCount: widget.items.length,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemBuilder: (context, index) {
          final isSelected = _selectedIndex == index;
          final item = widget.items[index];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ChoiceChip(
              label: Text(item.name),
              selected: isSelected,
              selectedColor: Theme.of(
                context,
              ).primaryColor, // لون الـ Chip عند الاختيار
              backgroundColor: Colors.grey[200], // لون الـ Chip الافتراضي
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedIndex = index;
                  });
                  // تمرير القيمة المختارة للـ Parent Widget
                  widget.onSelected(item.id);
                }
              },
            ),
          );
        },
      ),
    );
  }
}
