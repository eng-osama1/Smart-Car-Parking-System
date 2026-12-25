import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref("Users");
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  bool _isLoading = true;
  bool _initialLoaded = false;
  final List<_ParkedUser> _items = [];

  @override
  void initState() {
    super.initState();

    _usersRef.onValue.listen((event) {
      if (!mounted) return;

      if (event.snapshot.value == null) {
        _syncWithParked([]);
        return;
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>;

      final parkedEntries = data.entries.where((entry) {
        final user = entry.value;
        final isParking = user['isParking'];
        if (isParking is bool) return isParking;
        if (isParking is String) return isParking.toLowerCase() == 'true';
        return false;
      }).toList();

      _syncWithParked(parkedEntries);
    });
  }

  void _syncWithParked(List<MapEntry<dynamic, dynamic>> parkedEntries) {
    setState(() {
      _isLoading = false;
    });

    parkedEntries.sort((a, b) {
      final aSlot =
          int.tryParse(a.value['parking_index']?.toString() ?? '0') ?? 0;
      final bSlot =
          int.tryParse(b.value['parking_index']?.toString() ?? '0') ?? 0;
      return aSlot.compareTo(bSlot);
    });

    final List<_ParkedUser> newList = parkedEntries
        .map((e) => _ParkedUser(id: e.key.toString(), data: e.value))
        .toList();

    if (!_initialLoaded) {
      _items.clear();
      _items.addAll(newList);
      _initialLoaded = true;
      setState(() {});
      return;
    }

    final newIds = newList.map((e) => e.id).toSet();

    for (int i = _items.length - 1; i >= 0; i--) {
      final oldItem = _items[i];
      if (!newIds.contains(oldItem.id)) {
        final removedItem = _items.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) => _buildAnimatedTile(
            removedItem.data,
            animation,
            isDismissed: true,
          ),
          duration: const Duration(milliseconds: 900),
        );
      }
    }

    final existingIds = _items.map((e) => e.id).toSet();
    for (int i = 0; i < newList.length; i++) {
      final newItem = newList[i];
      if (!existingIds.contains(newItem.id)) {
        _items.insert(i, newItem);
        _listKey.currentState?.insertItem(
          i,
          duration: const Duration(milliseconds: 900),
        );
      } else {
        final existingIndex = _items.indexWhere(
          (item) => item.id == newItem.id,
        );
        if (existingIndex != -1) {
          _items[existingIndex] = _ParkedUser(
            id: newItem.id,
            data: newItem.data,
          );
        }
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final spinnerColor = isDark ? Colors.tealAccent : const Color(0xff0f766e);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        title: const Text(
          'Parking Slots',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff0f766e), Color(0xff14b8a6)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: spinnerColor))
          : Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  padding: const EdgeInsets.all(16),
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) {
                    final user = _items[index].data;
                    return _buildAnimatedTile(user, animation);
                  },
                ),
                if (_items.isEmpty && !_isLoading)
                  Center(
                    child: _buildEmptyState(
                      title: "No parked cars",
                      message: "All parking spots are currently free.",
                      textColor: textColor,
                    ),
                  ),
              ],
            ),
    );
  }

  // ------------ UI helpers ------------

  Widget _buildAnimatedTile(
    dynamic user,
    Animation<double> animation, {
    bool? isDismissed,
  }) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
            .animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
        child: _buildCarTile(user, isDismissed: isDismissed),
      ),
    );
  }

  Widget _buildCarTile(dynamic user, {bool? isDismissed}) {
    final name = user['Name'] ?? "Unknown";
    final slot = user['parking_index']?.toString() ?? "-";
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamic gradient for dark/light + dismissal
    final List<Color> gradientColors;
    if (isDismissed == true) {
      gradientColors = [
        const Color.fromARGB(255, 127, 29, 29),
        const Color.fromARGB(255, 255, 68, 68),
      ];
    } else {
      gradientColors = isDark
          ? [
              const Color(0xff0f766e).withOpacity(0.8),
              const Color(0xff14b8a6).withOpacity(0.6),
            ]
          : [const Color(0xff0f766e), const Color(0xff14b8a6)];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Car icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            // Name + slot
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.local_parking_rounded,
                        size: 18,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Slot $slot",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Parked indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "PARKED",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    String title = "No data",
    String message = "",
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_parking_outlined,
            size: 72,
            color: textColor.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: textColor.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParkedUser {
  final String id;
  final dynamic data;
  _ParkedUser({required this.id, required this.data});
}
