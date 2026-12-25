import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';

// ==========================================
// 1. CONSTANTS & STYLING
// ==========================================
class AppColors {
  static const List<Color> pieColors = [
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF6F3DD6),
    Color(0xFFEF4444),
  ];
}

// ==========================================
// 2. DATA MODELS
// ==========================================
class UserModel {
  final String id;
  final String name;
  final double bill;

  UserModel({required this.id, required this.name, required this.bill});

  factory UserModel.fromRTDB(String id, Map<dynamic, dynamic> data) {
    final name = data['Name']?.toString() ?? 'Unknown';
    final billRaw = data['bill'];
    double bill;
    if (billRaw is num) {
      bill = billRaw.toDouble();
    } else {
      bill = double.tryParse(billRaw?.toString() ?? '0') ?? 0.0;
    }
    return UserModel(id: id, name: name, bill: bill);
  }
}

// ==========================================
// 3. MAIN DASHBOARD SCREEN
// ==========================================
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref("Users");

  // IQD formatter – adds comma separators, no decimals
  final NumberFormat _currencyFormatter = NumberFormat('#,###', 'en_US');

  List<UserModel> _users = [];
  double _totalRevenue = 0;
  double _highestBill = 0;
  double _averageBill = 0;
  bool _isLoading = true;

  String _selectedFilter = 'Default';
  final List<String> _filters = [
    'Default',
    'Highest Bill',
    'Lowest Bill',
    'Top 3',
  ];

  @override
  void initState() {
    super.initState();
    _usersRef.onValue.listen((event) {
      if (!mounted) return;
      final snapshot = event.snapshot;
      if (snapshot.value == null) {
        _updateData(users: [], total: 0, highest: 0);
        return;
      }

      final data = snapshot.value as Map<dynamic, dynamic>;
      final List<UserModel> parsedUsers = [];
      double total = 0;
      double highest = 0;

      data.forEach((key, value) {
        if (value is Map) {
          final user = UserModel.fromRTDB(key.toString(), value);
          parsedUsers.add(user);
          total += user.bill;
          if (user.bill > highest) highest = user.bill;
        }
      });

      _updateData(users: parsedUsers, total: total, highest: highest);
    });
  }

  void _updateData({
    required List<UserModel> users,
    required double total,
    required double highest,
  }) {
    setState(() {
      _users = users;
      _totalRevenue = total;
      _highestBill = highest;
      _averageBill = users.isNotEmpty ? total / users.length : 0;
      _isLoading = false;
    });
  }

  List<UserModel> _applyFilter(List<UserModel> users) {
    List<UserModel> list = List.from(users);
    switch (_selectedFilter) {
      case 'Highest Bill':
        list.sort((a, b) => b.bill.compareTo(a.bill));
        break;
      case 'Lowest Bill':
        list.sort((a, b) => a.bill.compareTo(b.bill));
        break;
      case 'Top 3':
        list.sort((a, b) => b.bill.compareTo(a.bill));
        if (list.length > 3) list = list.sublist(0, 3);
        break;
      default:
        break;
    }
    return list;
  }

  bool _isMobile(double width) => width < 600;
  bool _isTablet(double width) => width >= 600 && width <= 1024;
  bool _isDesktop(double width) => width > 1024;

  // Helper to format a number as IQD with comma separators
  String _formatIQD(double value) => '${_currencyFormatter.format(value)} IQD';

  @override
  Widget build(BuildContext context) {
    // --- Theme‑aware colors ---
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).colorScheme.surface;
    final textPrimary = Theme.of(context).colorScheme.onSurface;
    final textSecondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final gridColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    double horizontalPadding = _isDesktop(screenWidth) ? 32.0 : 16.0;
    double headerFontSize = _isMobile(screenWidth) ? 20.0 : 24.0;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        title: Text(
          'Billing Analytics',
          style: TextStyle(
            color: Colors.white,
            fontSize: headerFontSize,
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
          ? Center(child: CircularProgressIndicator(color: textPrimary))
          : _users.isEmpty
          ? Center(
              child: Text(
                'No users found.',
                style: TextStyle(color: textPrimary),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCards(
                    isDark: isDark,
                    cardColor: cardColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 24),
                  _buildBarChartCard(
                    screenHeight,
                    screenWidth,
                    isDark: isDark,
                    cardColor: cardColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    gridColor: gridColor,
                  ),
                  const SizedBox(height: 24),
                  _buildPieChartCard(
                    screenWidth,
                    cardColor: cardColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  // ══════════════════════ SUMMARY CARDS ══════════════════════
  Widget _buildSummaryCards({
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      children: [
        Expanded(
          child: FadeSlideAnimator(
            delayMs: 0,
            child: SummaryCard(
              title: 'Total Revenue',
              value: _formatIQD(_totalRevenue),
              icon: Icons.attach_money,
              color: Colors.green,
              isDarkMode: isDark,
              cardColor: cardColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FadeSlideAnimator(
            delayMs: 150,
            child: SummaryCard(
              title: 'Highest Bill',
              value: _formatIQD(_highestBill),
              icon: Icons.trending_up,
              color: Colors.orange,
              isDarkMode: isDark,
              cardColor: cardColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FadeSlideAnimator(
            delayMs: 300,
            child: SummaryCard(
              title: 'Average Bill',
              value: _formatIQD(_averageBill),
              icon: Icons.pie_chart_outline,
              color: Colors.blue,
              isDarkMode: isDark,
              cardColor: cardColor,
              textPrimary: textPrimary,
              textSecondary: textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════ BAR CHART CARD ═══════════════════
  Widget _buildBarChartCard(
    double screenHeight,
    double screenWidth, {
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
    required Color textSecondary,
    required Color gridColor,
  }) {
    final filteredUsers = _applyFilter(_users);
    double chartHeight = (screenHeight * 0.35).clamp(300.0, 500.0);
    double titleFontSize = _isMobile(screenWidth) ? 14.0 : 16.0;
    double padding = _isMobile(screenWidth) ? 16.0 : 24.0;

    return Container(
      height: chartHeight,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'User Billing Overview',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          color: textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Comparison of user bills',
                      style: TextStyle(
                        fontSize: _isMobile(screenWidth) ? 14 : 16,
                        color: textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedFilter,
                icon: Icon(Icons.filter_list, size: 20, color: textSecondary),
                underline: const SizedBox(),
                style: TextStyle(
                  color: textPrimary,
                  fontSize: _isMobile(screenWidth) ? 12 : 13,
                  fontWeight: FontWeight.w600,
                ),
                dropdownColor: cardColor,
                items: _filters.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _selectedFilter = newValue;
                        });
                      }
                    });
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: UsersBarChart(
              key: ValueKey(_selectedFilter),
              users: filteredUsers,
              highestBill: _highestBill,
              isMobile: _isMobile(screenWidth),
              isDarkMode: isDark,
              textSecondary: textSecondary,
              gridColor: gridColor,
              formatIQD: _formatIQD, // pass the formatter
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════ PIE CHART CARD ═══════════════════
  Widget _buildPieChartCard(
    double screenWidth, {
    required Color cardColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    bool mobile = _isMobile(screenWidth);
    double padding = mobile ? 16.0 : 24.0;
    double titleFontSize = mobile ? 14.0 : 16.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Revenue Distribution',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Percentage per user',
            style: TextStyle(fontSize: mobile ? 11 : 12, color: textSecondary),
          ),
          const SizedBox(height: 24),
          mobile
              ? Column(
                  children: [
                    _buildPieChartVisuals(
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                    const SizedBox(height: 32),
                    _buildPieChartLegend(
                      isMobile: true,
                      textPrimary: textPrimary,
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildPieChartVisuals(
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: _buildPieChartLegend(
                        isMobile: false,
                        textPrimary: textPrimary,
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildPieChartVisuals({
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 65,
              sections: _users.asMap().entries.map((entry) {
                final index = entry.key;
                final user = entry.value;
                final percentage = _totalRevenue == 0
                    ? 0
                    : (user.bill / _totalRevenue) * 100;

                return PieChartSectionData(
                  color:
                      AppColors.pieColors[index % AppColors.pieColors.length],
                  value: user.bill,
                  title: '${percentage.toStringAsFixed(0)}%',
                  radius: 50,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _formatIQD(_totalRevenue),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartLegend({
    required bool isMobile,
    required Color textPrimary,
  }) {
    return Wrap(
      alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
      spacing: 16,
      runSpacing: 12,
      children: _users.asMap().entries.map((entry) {
        final index = entry.key;
        final user = entry.value;
        return SizedBox(
          width: isMobile ? MediaQuery.of(context).size.width * 0.35 : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      AppColors.pieColors[index % AppColors.pieColors.length],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  user.name,
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 13,
                    color: textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // String _formatIQD(double value) => '${_currencyFormatter.format(value)} IQD';
}

// ==========================================
// 4. REUSABLE WIDGETS
// ==========================================

/// Fade + Slide animation wrapper
class FadeSlideAnimator extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const FadeSlideAnimator({Key? key, required this.child, this.delayMs = 0})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

/// Summary card with theme support
class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDarkMode;
  final Color cardColor;
  final Color textPrimary;
  final Color textSecondary;

  const SummaryCard({
    Key? key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDarkMode,
    required this.cardColor,
    required this.textPrimary,
    required this.textSecondary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double valueFontSize = width < 150 ? 16 : 18;
        double titleFontSize = width < 150 ? 10 : 12;

        return Container(
          height: 160,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isDarkMode ? 0.2 : 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: titleFontSize,
                  color: textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bar chart widget with dark mode support
class UsersBarChart extends StatelessWidget {
  final List<UserModel> users;
  final double highestBill;
  final bool isMobile;
  final bool isDarkMode;
  final Color textSecondary;
  final Color gridColor;
  final String Function(double) formatIQD; // new parameter

  const UsersBarChart({
    Key? key,
    required this.users,
    required this.highestBill,
    required this.isMobile,
    required this.isDarkMode,
    required this.textSecondary,
    required this.gridColor,
    required this.formatIQD,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double barWidth = isMobile ? 16 : 24;

    return BarChart(
      BarChartData(
        maxY: highestBill * 1.2,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) =>
                (isDarkMode ? Colors.grey[800] : const Color(0xFF1E293B))
                    ?.withValues(alpha: 0.9) ??
                const Color(0xFF1E293B).withValues(alpha: 0.9),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            tooltipMargin: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final user = users[groupIndex];
              return BarTooltipItem(
                '${user.name}\n',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                children: [
                  TextSpan(
                    text: formatIQD(user.bill),
                    style: const TextStyle(
                      color: Color(0xFFFCD34D),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                if (value.toInt() >= 0 && value.toInt() < users.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 10.0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        users[value.toInt()].name,
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: isMobile ? 10 : 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: isMobile ? 45 : 55,
              interval:
                  (highestBill * 1.2) / 5, // ← must match gridData interval
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Text(
                  NumberFormat.compact().format(value),
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: isMobile ? 10 : 11,
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (highestBill * 1.2) / 5, // ← dynamic interval
          getDrawingHorizontalLine: (value) =>
              FlLine(color: gridColor, strokeWidth: 1, dashArray: [5, 5]),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(users.length, (index) {
          final user = users[index];
          final isHighest = user.bill == highestBill;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: user.bill,
                width: barWidth,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                gradient: LinearGradient(
                  colors: isHighest
                      ? [const Color(0xFFF59E0B), const Color(0xFFFCD34D)]
                      : [const Color(0xFF3B82F6), const Color(0xFF60A5FA)],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: highestBill * 1.2,
                  color: gridColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          );
        }),
      ),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutQuart,
    );
  }
}
