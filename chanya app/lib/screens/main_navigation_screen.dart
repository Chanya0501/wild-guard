import 'dart:async';
import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../models/device_location.dart';
import '../widgets/bottom_nav_bar.dart';
import '../services/officer_alert_notification_service.dart';
import '../services/supabase_service.dart';
import 'dashboard_screen.dart';
import 'alerts_screen.dart';
import 'map_screen.dart';
import 'history_screen.dart';
import 'chatbot_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  
  final SupabaseService _supabaseService = SupabaseService();
  StreamSubscription<List<Alert>>? _alertSubscription;
  StreamSubscription<List<DeviceLocation>>? _locationSubscription;

  // Real-time alerts data from Supabase
  List<Alert> _alerts = [];
  List<DeviceLocation> _deviceLocations = [];

  @override
  void initState() {
    super.initState();
    _setupSupabaseSubscription();
    // One-shot load so History / lists are not empty until the realtime stream catches up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAlertsFromServer();
    });
  }

  void _setupSupabaseSubscription() {
    _alertSubscription = _supabaseService.streamDeviceEvents().listen(
      (alerts) {
        OfficerAlertNotificationService.instance.onAlertsUpdated(alerts);
        if (mounted) {
          setState(() {
            _alerts = alerts;
          });
        }
      },
      onError: (error) {
        debugPrint('Error listening to Supabase stream: $error');
      },
    );

    _locationSubscription = _supabaseService.streamLatestDeviceLocations().listen(
      (locs) {
        if (!mounted) return;
        setState(() {
          _deviceLocations = locs;
        });
      },
      onError: (error) {
        debugPrint('Error listening to Supabase location stream: $error');
      },
    );
  }

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _refreshAlertsFromServer() async {
    final list = await _supabaseService.fetchDeviceEvents();
    await OfficerAlertNotificationService.instance.onAlertsUpdated(list);
    if (mounted) {
      setState(() {
        _alerts = list;
      });
    }
  }

  void _updateAlert(Alert updatedAlert) {
    // 1. Send update to Supabase Database
    _supabaseService.updateAlertStatus(updatedAlert.id, updatedAlert.status);

    // 2. Optimistically update local UI state immediately
    setState(() {
      final index = _alerts.indexWhere((a) => a.id == updatedAlert.id);
      if (index != -1) {
        _alerts[index] = updatedAlert;
      }
    });
  }

  @override
  void dispose() {
    _alertSubscription?.cancel();
    _locationSubscription?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(), // Disable swipe navigation
        children: [
          DashboardScreenContent(
            alerts: _alerts,
            onNavigateToMap: () => _onNavTap(2),
            onAlertUpdated: _updateAlert,
          ),
          AlertsScreen(
            alerts: _alerts,
            onAlertUpdated: _updateAlert,
          ),
          MapScreen(alerts: _alerts, deviceLocations: _deviceLocations),
          HistoryScreen(
            alerts: _alerts,
            onRefresh: _refreshAlertsFromServer,
          ),
          const ChatbotScreen(),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

