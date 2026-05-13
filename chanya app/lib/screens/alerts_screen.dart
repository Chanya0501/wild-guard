import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/alert_model.dart';
import '../widgets/alert_card.dart';
import 'alert_details_screen.dart';

class AlertsScreen extends StatefulWidget {
  final List<Alert> alerts;
  final Function(Alert)? onAlertUpdated;

  const AlertsScreen({
    super.key,
    required this.alerts,
    this.onAlertUpdated,
  });

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _selectedStatusFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Alert> get _filteredAlerts {
    var filtered = widget.alerts;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((alert) {
        return alert.typeLabel.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            alert.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            alert.id.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Filter by alert type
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

    // Filter by status
    if (_selectedStatusFilter != 'All') {
      filtered = filtered.where((alert) {
        switch (_selectedStatusFilter) {
          case 'Pending':
            return alert.status == AlertStatus.pending;
          case 'Confirmed':
            return alert.status == AlertStatus.confirmed;
          case 'False Alarm':
            return alert.status == AlertStatus.falseAlarm;
          default:
            return true;
        }
      }).toList();
    }

    // Sort by timestamp (newest first)
    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return filtered;
  }

  int get _pendingCount {
    return widget.alerts.where((a) => a.status == AlertStatus.pending).length;
  }

  int get _confirmedCount {
    return widget.alerts.where((a) => a.status == AlertStatus.confirmed).length;
  }

  Future<void> _onRefresh() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));
    // Refresh logic would go here
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Search Alerts'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search by type, location, or ID...',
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
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Alerts',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Alert Type Filter
              Text(
                'Alert Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Gunshot', 'Vehicle', 'Human', 'Animal'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedFilter = filter;
                      });
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                    checkmarkColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              // Status Filter
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Pending', 'Confirmed', 'False Alarm'].map((filter) {
                  final isSelected = _selectedStatusFilter == filter;
                  return FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setModalState(() {
                        _selectedStatusFilter = filter;
                      });
                      setState(() {
                        _selectedStatusFilter = filter;
                      });
                    },
                    selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                    checkmarkColor: AppTheme.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final isVerySmallScreen = size.height < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          // Search button
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.search),
                if (_searchQuery.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showSearchDialog,
            tooltip: 'Search',
          ),
          // Filter button
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (_selectedFilter != 'All' || _selectedStatusFilter != 'All')
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterBottomSheet,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppTheme.primaryColor,
        child: CustomScrollView(
          slivers: [
            // Statistics Cards
            if (!isVerySmallScreen)
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Total',
                          widget.alerts.length.toString(),
                          Icons.notifications,
                          AppTheme.primaryColor,
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 8 : 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Pending',
                          _pendingCount.toString(),
                          Icons.pending,
                          AppTheme.accentColor,
                        ),
                      ),
                      SizedBox(width: isSmallScreen ? 8 : 12),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          'Confirmed',
                          _confirmedCount.toString(),
                          Icons.check_circle,
                          AppTheme.successColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Active Filters Display
            if (_searchQuery.isNotEmpty || _selectedFilter != 'All' || _selectedStatusFilter != 'All')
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
                          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                        ),
                      if (_selectedFilter != 'All')
                        Chip(
                          label: Text('Type: $_selectedFilter'),
                          onDeleted: () {
                            setState(() {
                              _selectedFilter = 'All';
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                          backgroundColor: AppTheme.accentColor.withValues(alpha: 0.1),
                        ),
                      if (_selectedStatusFilter != 'All')
                        Chip(
                          label: Text('Status: $_selectedStatusFilter'),
                          onDeleted: () {
                            setState(() {
                              _selectedStatusFilter = 'All';
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                          backgroundColor: AppTheme.successColor.withValues(alpha: 0.1),
                        ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedFilter = 'All';
                            _selectedStatusFilter = 'All';
                            _searchController.clear();
                          });
                        },
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Clear All'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Alerts List
            _filteredAlerts.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_off,
                            size: isVerySmallScreen ? 64 : 80,
                            color: AppTheme.textSecondary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty || _selectedFilter != 'All' || _selectedStatusFilter != 'All'
                                ? 'No alerts match your filters'
                                : 'No alerts available',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchQuery.isNotEmpty || _selectedFilter != 'All' || _selectedStatusFilter != 'All'
                                ? 'Try adjusting your search or filters'
                                : 'New alerts will appear here',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                          ),
                          if (_searchQuery.isNotEmpty || _selectedFilter != 'All' || _selectedStatusFilter != 'All')
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _selectedFilter = 'All';
                                    _selectedStatusFilter = 'All';
                                    _searchController.clear();
                                  });
                                },
                                icon: const Icon(Icons.clear_all),
                                label: const Text('Clear Filters'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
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
                                builder: (_) => AlertDetailsScreen(
                                  alert: _filteredAlerts[index],
                                  onAlertUpdated: widget.onAlertUpdated,
                                ),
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
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

