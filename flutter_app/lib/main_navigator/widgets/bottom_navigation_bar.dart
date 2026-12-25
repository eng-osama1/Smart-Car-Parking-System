import 'package:flutter/material.dart';
import 'package:flutter_application_1/main_navigator/widgets/bottom_navigation_bar_item_widget.dart';

class BottomNavigationBarWidget extends StatelessWidget {
  final List<BottomNavigationBarItemModel> items;
  final Color? backgroundColor;
  final Function(int)? onTap;
  final EdgeInsetsGeometry padding;
  final double? height;

  const BottomNavigationBarWidget({
    super.key,
    this.backgroundColor,
    required this.items,
    this.onTap,
    required this.padding,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final Color barColor = backgroundColor ?? Colors.white;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.transparent,
        child: Container(
          height: height ?? 60,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: padding,
            child: Row(children: _buildItems()),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildItems() {
    final List<Widget> bottomNavigationBarItems = [];
    for (var item in items) {
      bottomNavigationBarItems.add(_buildItem(item));
    }
    return bottomNavigationBarItems;
  }

  Widget _buildItem(BottomNavigationBarItemModel item) {
    final Color activeBgColor = Colors.black.withValues(alpha: 0.1);
    final Color activeIconColor = item.iconColor ?? Colors.teal;
    final Color inactiveIconColor = item.iconColor ?? Colors.grey.shade700;

    return Flexible(
      // 🔥 Active item gets more width so the label can show fully
      flex: item.isActive ? 2 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final tappedIndex = items.indexWhere((current) => current == item);
          if (onTap != null) onTap!(tappedIndex);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: item.isActive ? activeBgColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: 22,
                color: item.isActive ? activeIconColor : inactiveIconColor,
              ),
              if (item.isActive) ...[
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
