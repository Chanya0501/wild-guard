import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/alert_model.dart';
import '../widgets/alert_card.dart';
import 'alert_details_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.alerts,
    this.onRefresh,
  });

  /// Live `device_events` from Supabase (same feed as Dashboard / Alerts).
  final List<Alert> alerts;

  /// Pull-to-refresh: reload from PostgREST (optional).
  final Future<void> Function()? onRefresh;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'All';
  DateTime _selectedDate = DateTime.now();
  DateTimeRange? _dateRange;
  bool _isListView = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Alert> get _resolvedAlerts =>
      widget.alerts.where((a) => a.status != AlertStatus.pending).toList();

  /// Activity trend: count of resolved alerts per calendar day for the last 7 days.
  List<FlSpot> get _activityData {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final source = _resolvedAlerts;
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      final count = source.where((a) {
        final d = DateTime(a.timestamp.year, a.timestamp.month, a.timestamp.day);
        return d.year == day.year && d.month == day.month && d.day == day.day;
      }).length;
      return FlSpot(index.toDouble(), count.toDouble());
    });
  }

  List<Alert> get _filteredAlerts {
    var filtered = List<Alert>.from(_resolvedAlerts);

    // Filter by date range
    if (_dateRange != null) {
      filtered = filtered.where((alert) {
        return alert.timestamp.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
            alert.timestamp.isBefore(_dateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    // Filter by type
    if (_selectedFilter != 'All') {
      filtered = filtered.where((alert) {
        switch (_selectedFilter) {
          case 'Gunshot':
            return alert.type == AlertType.gunshot;
          case 'Vehicle':
            return alert.type == AlertType.vehicleMovement;
          case 'Human':
            return alert.type == AlertType.humanPresence;
          case 'Animal':
            return alert.type == AlertType.animalSound;
          default:
            return true;
        }
      }).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((alert) {
        return alert.typeLabel.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            alert.location.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  int get _totalAlerts => _filteredAlerts.length;
  int get _confirmedAlerts => _filteredAlerts.where((a) => a.status == AlertStatus.confirmed).length;
  int get _gunshotAlerts => _filteredAlerts.where((a) => a.type == AlertType.gunshot).length;

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  void _navigateDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Alerts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            RadioGroup<String>(
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
                Navigator.pop(context);
              },
              child: Column(
                children: ['All', 'Gunshot', 'Vehicle', 'Human', 'Animal'].map((filter) {
                  return RadioListTile<String>(
                    title: Text(filter),
                    value: filter,
                    activeColor: AppTheme.primaryColor,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Export History'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exporting to CSV...')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exporting to PDF...')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final isVerySmallScreen = size.height < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          // Search
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('Search History'),
                  content: TextField(
                    controller: _searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search by type or location...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Clear'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              );
            },
          ),
          // Export
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _showExportDialog,
            tooltip: 'Export',
          ),
          // Menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') {
                _showExportDialog();
              } else if (value == 'clear_filters') {
                setState(() {
                  _selectedFilter = 'All';
                  _dateRange = null;
                  _searchQuery = '';
                  _searchController.clear();
                });
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download, size: 20),
                    SizedBox(width: 12),
                    Text('Export Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_filters',
                child: Row(
                  children: [
                    Icon(Icons.clear_all, size: 20),
                    SizedBox(width: 12),
                    Text('Clear Filters'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            if (widget.onRefresh != null) {
              await widget.onRefresh!();
            }
            if (mounted) {
              messenger.showSnackBar(
                SnackBar(
                  content: const Text('History updated'),
                  backgroundColor: AppTheme.primaryColor,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text('Could not refresh: $e'),
                  backgroundColor: Colors.red.shade700,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        },
        color: AppTheme.primaryColor,
        child: CustomScrollView(
          slivers: [
            // Filter Section
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                color: AppTheme.cardBackground,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Filter Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Row(
                          children: [
                            // Filter Button
                            OutlinedButton.icon(
                              onPressed: _showFilterDialog,
                              icon: Stack(
                                children: [
                                  const Icon(Icons.filter_list, size: 18),
                                  if (_selectedFilter != 'All')
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.warningColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              label: Text(_selectedFilter),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // View Toggle
                            IconButton(
                              icon: Icon(_isListView ? Icons.grid_view : Icons.list),
                              onPressed: () {
                                setState(() {
                                  _isListView = !_isListView;
                                });
                              },
                              tooltip: _isListView ? 'Grid View' : 'List View',
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: isVerySmallScreen ? 8 : 12),
                    
                    // Date Range Display
                    if (_dateRange != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today, size: 16, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${DateFormat('MMM d').format(_dateRange!.start)} - ${DateFormat('MMM d, yyyy').format(_dateRange!.end)}',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  _dateRange = null;
                                });
                              },
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        DateFormat('MMMM yyyy').format(_selectedDate),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    
                    SizedBox(height: isVerySmallScreen ? 8 : 12),
                    
                    // Date Navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Date Range Picker
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _selectDateRange,
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: const Text('Select Date Range'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: isVerySmallScreen ? 8 : 12,
                                vertical: isVerySmallScreen ? 8 : 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Date Navigation
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left),
                              onPressed: () => _navigateDate(-1),
                              tooltip: 'Previous day',
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.lightGray,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                DateFormat('MMM d, yyyy').format(_selectedDate),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.chevron_right),
                              onPressed: () => _navigateDate(1),
                              tooltip: 'Next day',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Statistics Cards
            if (!isVerySmallScreen)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Total',
                          _totalAlerts.toString(),
                          Icons.history,
                          AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Confirmed',
                          _confirmedAlerts.toString(),
                          Icons.check_circle,
                          AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Gunshots',
                          _gunshotAlerts.toString(),
                          Icons.gps_fixed,
                          AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Search/Filter Chips
            if (_searchQuery.isNotEmpty || _selectedFilter != 'All' || _dateRange != null)
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_searchQuery.isNotEmpty)
                        Chip(
                          label: Text('Search: $_searchQuery'),
                          onDeleted: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                        ),
                      if (_selectedFilter != 'All')
                        Chip(
                          label: Text('Filter: $_selectedFilter'),
                          onDeleted: () {
                            setState(() {
                              _selectedFilter = 'All';
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                        ),
                      if (_dateRange != null)
                        Chip(
                          label: Text('Date: ${DateFormat('MMM d').format(_dateRange!.start)}-${DateFormat('MMM d').format(_dateRange!.end)}'),
                          onDeleted: () {
                            setState(() {
                              _dateRange = null;
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                        ),
                      if (_searchQuery.isNotEmpty || _selectedFilter != 'All' || _dateRange != null)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = 'All';
                              _dateRange = null;
                              _searchController.clear();
                            });
                          },
                          child: const Text('Clear All'),
                        ),
                    ],
                  ),
                ),
              ),

            // Activity Trend Graph
            SliverToBoxAdapter(
              child: Container(
                height: isVerySmallScreen ? 160 : (isSmallScreen ? 180 : 200),
                margin: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Activity Trend History',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Last 7 days',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: isVerySmallScreen ? 8 : 16),
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          minY: 0,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 1,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: AppTheme.lightGray,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) {
                                  final now = DateTime.now();
                                  final today =
                                      DateTime(now.year, now.month, now.day);
                                  final idx = value.toInt();
                                  if (idx < 0 || idx > 6) {
                                    return const SizedBox.shrink();
                                  }
                                  final day =
                                      today.subtract(Duration(days: 6 - idx));
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      DateFormat('E').format(day),
                                      style: TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 10,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 10,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border(
                              bottom: BorderSide(color: AppTheme.lightGray),
                              left: BorderSide(color: AppTheme.lightGray),
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _activityData,
                              isCurved: true,
                              color: AppTheme.primaryColor,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 4,
                                    color: AppTheme.primaryColor,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Historical Alerts List
            _filteredAlerts.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history,
                            size: 80,
                            color: AppTheme.textSecondary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No history found',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your filters or date range',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return AlertCard(
                          alert: _filteredAlerts[index],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlertDetailsScreen(alert: _filteredAlerts[index]),
                              ),
                            );
                          },
                        );
                      },
                      childCount: _filteredAlerts.length,
                    ),
                  ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
