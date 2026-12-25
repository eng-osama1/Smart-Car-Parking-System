import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart'; // <-- add this import for NumberFormat

class Page2 extends StatefulWidget {
  const Page2({super.key});

  @override
  State<Page2> createState() => _Page2State();
}

class _Page2State extends State<Page2> {
  final DatabaseReference usersRef = FirebaseDatabase.instance.ref("Users");
  Map<dynamic, dynamic> users = {};
  bool isLoading = true;

  // Formatter for Iraqi Dinar (IQD) – adds comma separators and IQD suffix
  final NumberFormat iqdFormatter = NumberFormat('#,###', 'en_US');

  @override
  void initState() {
    super.initState();
    usersRef.onValue.listen((event) {
      if (!mounted) return;
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        setState(() {
          users = data;
          isLoading = false;
        });
      } else {
        setState(() {
          users = {};
          isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final cardColor = Theme.of(context).colorScheme.surface;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        title: const Text(
          'All Users',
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
      body: Builder(
        builder: (_) {
          if (isLoading) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (users.isEmpty) {
            return _buildEmptyState(isDark: isDark);
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final key = users.keys.elementAt(index);
              final user = users[key];
              return _buildUserCard(
                user,
                isDark: isDark,
                cardColor: cardColor,
                textColor: textColor,
                primaryColor: primaryColor,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildUserCard(
    dynamic user, {
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required Color primaryColor,
  }) {
    final subtitleColor = isDark ? Colors.white70 : Colors.black54;

    // Format the bill nicely: e.g., 13231.1 → "13,231 IQD"
    final billRaw = user['bill'];
    String formattedBill = '-';
    if (billRaw != null) {
      final num billNum = (billRaw is num)
          ? billRaw
          : double.tryParse(billRaw.toString()) ?? 0;
      formattedBill = '${iqdFormatter.format(billNum)} IQD';
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.07),
            blurRadius: 10,
            spreadRadius: 3,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                user['Name'] ?? "Unknown",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Divider(color: isDark ? Colors.white24 : Colors.grey.shade300),
            const SizedBox(height: 10),
            _buildInfoRow(
              Icons.monetization_on,
              "Bill",
              formattedBill, // <-- use the formatted string
              iconColor: Colors.orange,
              textColor: textColor,
              subtitleColor: subtitleColor,
            ),
            _buildInfoRow(
              Icons.date_range,
              "Subscribe",
              user['date_of_subscribe']?.toString() ?? "-",
              iconColor: Colors.blue,
              textColor: textColor,
              subtitleColor: subtitleColor,
            ),
            _buildInfoRow(
              Icons.lock_clock,
              "Expire",
              user['expire_date']?.toString() ?? "-",
              iconColor: Colors.redAccent,
              textColor: textColor,
              subtitleColor: subtitleColor,
            ),
            _buildInfoRow(
              Icons.timelapse,
              "Time",
              user['time_of_subscribe']?.toString() ?? "-",
              iconColor: Colors.teal,
              textColor: textColor,
              subtitleColor: subtitleColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? iconColor,
    required Color textColor,
    required Color subtitleColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? textColor, size: 20),
          const SizedBox(width: 6),
          Text(
            "$label:",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 15, color: subtitleColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required bool isDark}) {
    final textColor = isDark ? Colors.white70 : Colors.black87;
    final subColor = isDark ? Colors.white54 : Colors.grey.shade600;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_off_outlined,
              size: 72,
              color: textColor.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              "No users found",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "There are no registered users yet.\nOnce users subscribe, they will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: subColor),
            ),
          ],
        ),
      ),
    );
  }
}
