import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as lat_lng;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../models/alert_model.dart';
import '../widgets/alert_card.dart';
import 'alert_details_screen.dart';
import 'login_screen.dart';
import 'main_navigation_screen.dart';

// Dashboard content widget (without navigation)
class DashboardScreenContent extends StatefulWidget {
  final List<Alert> alerts;
  final VoidCallback? onNavigateToMap;
  final Function(Alert)? onAlertUpdated;

  const DashboardScreenContent({
    super.key,
    required this.alerts,
    this.onNavigateToMap,
    this.onAlertUpdated,
  });

  @override
  State<DashboardScreenContent> createState() => _DashboardScreenContentState();
}

class _DashboardScreenContentState extends State<DashboardScreenContent> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  bool _isSearchExpanded = false;

  String _displayName = 'Officer';
  String _roleLabel = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || !mounted) return;

    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('name, role')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;
      if (row != null) {
        final name = row['name'] as String?;
        final role = row['role'] as String?;
        setState(() {
          _displayName = (name != null && name.isNotEmpty) ? name : _fallbackName(user);
          _roleLabel = role ?? '';
        });
      } else {
        setState(() {
          _displayName = _fallbackName(user);
          _roleLabel = '';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _displayName = _fallbackName(user);
          _roleLabel = '';
        });
      }
    }
  }

  String _fallbackName(User user) {
    final meta = user.userMetadata;
    final fromMeta = meta != null ? meta['name'] as String? : null;
    if (fromMeta != null && fromMeta.isNotEmpty) return fromMeta;
    final email = user.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Officer';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _expandSearch() {
    setState(() => _isSearchExpanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _collapseSearch() {
    setState(() {
      _isSearchExpanded = false;
      _searchQuery = '';
      _searchController.clear();
    });
    _searchFocusNode.unfocus();
  }

  lat_lng.LatLng _getMiniMapCenter() {
    final alertsWithCoords = widget.alerts.where((a) => a.latitude != null && a.longitude != null).toList();
    if (alertsWithCoords.isEmpty) {
      return const lat_lng.LatLng(0, 0);
    }
    final avgLat = alertsWithCoords.map((a) => a.latitude!).reduce((a, b) => a + b) / alertsWithCoords.length;
    final avgLng = alertsWithCoords.map((a) => a.longitude!).reduce((a, b) => a + b) / alertsWithCoords.length;
    return lat_lng.LatLng(avgLat, avgLng);
  }

  void _showProfileMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppTheme.primaryColor,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          _roleLabel.isEmpty ? 'Wildlife Ranger' : _roleLabel,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {
                    Navigator.pop(context);
                    _showLogoutConfirm();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogoutConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout, color: AppTheme.primaryColor, size: 28),
            const SizedBox(width: 12),
            const Text('Logout'),
          ],
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await Supabase.instance.client.auth.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  List<Alert> get _filteredAlerts {
    var filtered = widget.alerts;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((alert) {
        return alert.typeLabel.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            alert.location.toLowerCase().contains(_searchQuery.toLowerCase());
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

    return filtered;
  }

  int get _pendingCount => widget.alerts.where((a) => a.status == AlertStatus.pending).length;
  int get _confirmedCount => widget.alerts.where((a) => a.status == AlertStatus.confirmed).length;
  int get _totalCount => widget.alerts.length;

  Future<void> _refreshAlerts() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Alerts refreshed'),
          backgroundColor: AppTheme.primaryColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    }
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
                if (value == null) return;
                setState(() {
                  _selectedFilter = value;
                });
                Navigator.pop(context);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...['All', 'Gunshot', 'Vehicle', 'Human', 'Animal'].map((filter) {
                    return RadioListTile<String>(
                      title: Text(filter),
                      value: filter,
                      activeColor: AppTheme.primaryColor,
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;
    final isVerySmallScreen = size.height < 600;

    return PopScope(
      canPop: !_isSearchExpanded,
      onPopInvokedWithResult: (didPop, result) {
        if (_isSearchExpanded) _collapseSearch();
      },
      child: Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: _isSearchExpanded ? 0 : 16,
        leading: _isSearchExpanded
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _collapseSearch,
                tooltip: 'Close search',
              )
            : null,
        title: _isSearchExpanded
            ? Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.lightGray),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        decoration: InputDecoration(
                          hintText: 'Search by type or location...',
                          hintStyle: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 15,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppTheme.textSecondary,
                            size: 22,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        style: const TextStyle(fontSize: 15),
                        textInputAction: TextInputAction.search,
                        onChanged: (value) => setState(() => _searchQuery = value),
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 22),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                      tooltip: 'Clear',
                    ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Dashboard'),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.filter_list, size: 24),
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
                    onPressed: _showFilterDialog,
                    tooltip: 'Filter alerts',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(40, 40),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
        actions: _isSearchExpanded
            ? null
            : [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _expandSearch,
                  tooltip: 'Search alerts',
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: _showLogoutConfirm,
                  tooltip: 'Logout',
                ),
              ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAlerts,
        color: AppTheme.primaryColor,
        child: CustomScrollView(
          slivers: [
            // Welcome Section
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
                color: AppTheme.cardBackground,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$_displayName!',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_drop_down),
                          onPressed: () {
                          _showProfileMenu();
                          },
                        ),
                      ],
                    ),
                    if (!isVerySmallScreen) ...[
                      const SizedBox(height: 16),
                      // Statistics Cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Total',
                              _totalCount.toString(),
                              Icons.notifications,
                              AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Pending',
                              _pendingCount.toString(),
                              Icons.pending,
                              AppTheme.accentColor,
                            ),
                          ),
                          const SizedBox(width: 12),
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
                    ],
                  ],
                ),
              ),
            ),

            // Search/Filter Bar (if active)
            if (_searchQuery.isNotEmpty || _selectedFilter != 'All')
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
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
                      if (_selectedFilter != 'All') ...[
                        if (_searchQuery.isNotEmpty) const SizedBox(width: 8),
                        Chip(
                          label: Text('Filter: $_selectedFilter'),
                          onDeleted: () {
                            setState(() {
                              _selectedFilter = 'All';
                            });
                          },
                          deleteIcon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedFilter = 'All';
                            _searchController.clear();
                          });
                        },
                        child: const Text('Clear All'),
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
                            Icons.inbox_outlined,
                            size: 80,
                            color: AppTheme.textSecondary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty || _selectedFilter != 'All'
                                ? 'No alerts found'
                                : 'No alerts yet',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchQuery.isNotEmpty || _selectedFilter != 'All'
                                ? 'Try adjusting your search or filter'
                                : 'Alerts will appear here when detected',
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

            // Mini Map Section
            SliverToBoxAdapter(
              child: Container(
                height: isVerySmallScreen ? 150 : (isSmallScreen ? 180 : 200),
                margin: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGray,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: _getMiniMapCenter(),
                          initialZoom: 10,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.wild_guard',
                          ),
                          MarkerLayer(
                            markers: widget.alerts
                                .where((alert) => alert.latitude != null && alert.longitude != null)
                                .map(
                                  (alert) => Marker(
                                    point: lat_lng.LatLng(alert.latitude!, alert.longitude!),
                                    width: 12,
                                    height: 12,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: alert.type == AlertType.gunshot
                                            ? AppTheme.warningColor
                                            : AppTheme.primaryColor,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    // View Full Map Button
                    Positioned(
                      bottom: isVerySmallScreen ? 8 : 16,
                      right: isVerySmallScreen ? 8 : 16,
                      child: ElevatedButton.icon(
                        onPressed: widget.onNavigateToMap,
                        icon: const Icon(Icons.fullscreen, size: 18),
                        label: const Text('View Full Map'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: isVerySmallScreen ? 12 : 16,
                            vertical: isVerySmallScreen ? 8 : 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: 16),
            ),
          ],
        ),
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
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

// Keep DashboardScreen for backward compatibility
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainNavigationScreen();
  }
}
