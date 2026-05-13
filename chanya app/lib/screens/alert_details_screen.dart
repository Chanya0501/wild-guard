import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as lat_lng;
import 'dart:io';
import '../theme/app_theme.dart';
import '../models/alert_model.dart';
import 'map_screen.dart';

class AlertDetailsScreen extends StatefulWidget {
  final Alert alert;
  final Function(Alert)? onAlertUpdated;

  const AlertDetailsScreen({
    super.key,
    required this.alert,
    this.onAlertUpdated,
  });

  @override
  State<AlertDetailsScreen> createState() => _AlertDetailsScreenState();
}

class InvestigationNote {
  final String id;
  final String content;
  final DateTime timestamp;
  final String user;

  InvestigationNote({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.user,
  });
}

class _AlertDetailsScreenState extends State<AlertDetailsScreen> {
  final TextEditingController _notesController = TextEditingController();
  final List<InvestigationNote> _investigationNotes = [];
  final List<AlertAction> _actionHistory = [];
  DateTime? _alertOpenedTime;
  late Alert _currentAlert;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentAlert = widget.alert;
    _alertOpenedTime = DateTime.now();
    // Load existing notes if any
    if (_currentAlert.description != null && _currentAlert.description!.isNotEmpty) {
      // Try to parse existing notes (for backward compatibility, treat as single note)
      _investigationNotes.add(InvestigationNote(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: _currentAlert.description!,
        timestamp: _currentAlert.timestamp,
        user: 'Officer John',
      ));
      _notesController.text = _currentAlert.description!;
    }
    _actionHistory.add(AlertAction(
      action: 'Alert opened',
      timestamp: DateTime.now(),
      user: 'Officer John',
    ));
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Color get _statusColor {
    switch (_currentAlert.status) {
      case AlertStatus.confirmed:
        return Colors.white; // White background for confirmed
      case AlertStatus.pending:
        return Colors.green[600]!; // Green for unconfirmed alerts
      case AlertStatus.falseAlarm:
        return AppTheme.warningColor; // Red
    }
  }


  String get _statusLabel {
    switch (_currentAlert.status) {
      case AlertStatus.confirmed:
        return 'Confirmed';
      case AlertStatus.pending:
        return 'Unconfirmed';
      case AlertStatus.falseAlarm:
        return 'False Alarm';
    }
  }

  String get _elapsedTime {
    if (_alertOpenedTime == null) return '0m';
    final duration = DateTime.now().difference(_alertOpenedTime!);
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
    return '${duration.inMinutes}m';
  }

  bool _canConfirmAlert() {
    // Check if evidence is added
    if (_currentAlert.evidence.isEmpty) {
      return false;
    }
    // Check if notes are added
    if (_investigationNotes.isEmpty) {
      return false;
    }
    return true;
  }

  void _markAsTrue() {
    // Validate mandatory requirements
    if (!_canConfirmAlert()) {
      final missingItems = <String>[];
      if (_currentAlert.evidence.isEmpty) {
        missingItems.add('Evidence');
      }
      if (_investigationNotes.isEmpty) {
        missingItems.add('Investigation Notes');
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: AppTheme.warningColor, size: 28),
              const SizedBox(width: 12),
              const Text('Cannot Confirm Alert'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'You cannot confirm this alert without completing the following mandatory requirements:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ...missingItems.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.close, color: AppTheme.warningColor, size: 20),
                        const SizedBox(width: 8),
                        Text(item),
                      ],
                    ),
                  )),
              const SizedBox(height: 16),
              const Text(
                'Please add evidence and investigation notes before confirming.',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successColor, size: 28),
            const SizedBox(width: 12),
            const Text('Confirm Alert'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to confirm this alert? This will mark it as a confirmed incident.',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.successColor, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Evidence: ${_currentAlert.evidence.length} file(s)',
                        style: TextStyle(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: AppTheme.successColor, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Notes: ${_investigationNotes.length} note(s)',
                          style: TextStyle(
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // Save investigation notes to alert description (combine all notes)
                final notesText = _investigationNotes
                    .map((note) => '${_formatDateTime(note.timestamp)} - ${note.content}')
                    .join('\n\n');
                _currentAlert = _currentAlert.copyWith(
                  status: AlertStatus.confirmed,
                  description: notesText.isNotEmpty ? notesText : _currentAlert.description,
                );
                _actionHistory.add(AlertAction(
                  action: 'Alert confirmed after investigation with ${_currentAlert.evidence.length} evidence file(s)',
                  timestamp: DateTime.now(),
                  user: 'Officer John',
                ));
              });
              
              // Update parent
              if (widget.onAlertUpdated != null) {
                widget.onAlertUpdated!(_currentAlert);
              }
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 12),
                      Expanded(child: Text('Alert confirmed successfully')),
                    ],
                  ),
                  backgroundColor: AppTheme.successColor,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _markAsFalse() {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.cancel, color: AppTheme.warningColor, size: 28),
            const SizedBox(width: 12),
            const Text('Mark as False Alarm'),
          ],
        ),
        content: const Text(
          'Are you sure this is a false alarm? This will mark the alert as invalid.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // Save investigation notes to alert description (combine all notes)
                final notesText = _investigationNotes
                    .map((note) => '${_formatDateTime(note.timestamp)} - ${note.content}')
                    .join('\n\n');
                _currentAlert = _currentAlert.copyWith(
                  status: AlertStatus.falseAlarm,
                  description: notesText.isNotEmpty ? notesText : _currentAlert.description,
                );
                _actionHistory.add(AlertAction(
                  action: 'Alert marked as false alarm after investigation',
                  timestamp: DateTime.now(),
                  user: 'Officer John',
                ));
              });
              
              // Update parent
              if (widget.onAlertUpdated != null) {
                widget.onAlertUpdated!(_currentAlert);
              }
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.white),
                      SizedBox(width: 12),
                      Expanded(child: Text('Alert marked as false alarm')),
                    ],
                  ),
                  backgroundColor: AppTheme.warningColor,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warningColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Mark as False'),
          ),
        ],
      ),
    );
  }


  void _viewMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapScreen(
          alerts: [_currentAlert],
        ),
      ),
    );
  }

  Future<void> _shareAlert() async {
    try {
      final String shareText = _buildShareText();
      await Clipboard.setData(ClipboardData(text: shareText));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Alert details copied to clipboard',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing alert: $e'),
            backgroundColor: AppTheme.warningColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _buildShareText() {
    final buffer = StringBuffer();
    buffer.writeln('🚨 Wild Guard Alert');
    buffer.writeln('');
    buffer.writeln('Alert ID: ${_currentAlert.id}');
    buffer.writeln('Type: ${_currentAlert.typeLabel}');
    buffer.writeln('Status: $_statusLabel');
    buffer.writeln('Location: ${_currentAlert.location}');
    buffer.writeln('Detected: ${_formatDateTime(_currentAlert.timestamp)}');
    
    if (_currentAlert.latitude != null && _currentAlert.longitude != null) {
      buffer.writeln('Coordinates: ${_currentAlert.latitude}, ${_currentAlert.longitude}');
    }
    
    if (_currentAlert.description != null && _currentAlert.description!.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('Description:');
      buffer.writeln(_currentAlert.description!);
    }
    
    if (_currentAlert.evidence.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('Evidence: ${_currentAlert.evidence.length} file(s) attached');
    }
    
    if (_investigationNotes.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('Investigation Notes:');
      for (var note in _investigationNotes) {
        buffer.writeln('${_formatDateTime(note.timestamp)} - ${note.content}');
        buffer.writeln('');
      }
    }
    
    return buffer.toString();
  }

  Future<void> _openDirections() async {
    if (_currentAlert.latitude == null || _currentAlert.longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Location coordinates not available'),
          backgroundColor: AppTheme.warningColor,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _actionHistory.add(AlertAction(
        action: 'Started navigation to alert zone via in-app map',
        timestamp: DateTime.now(),
        user: 'Officer John',
      ));
    });

    final arrived = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => MapScreen(
              alerts: [_currentAlert],
              focusAlertId: _currentAlert.id,
              simulateNavigation: true,
            ),
          ),
        ) ??
        false;

    if (!mounted) return;

    if (arrived) {
      _onZoneReached();
    }
  }

  void _onZoneReached() {
    if (!mounted) return;
    
    setState(() {
      _actionHistory.add(AlertAction(
        action: 'Reached alert zone - Navigation automatically closed',
        timestamp: DateTime.now(),
        user: 'Officer John',
      ));
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'You have reached the alert zone. Navigation closed automatically.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  // Distance calculation method reserved for future real-time location tracking
  // Will be used when integrating geolocator package for actual GPS tracking
  // double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  //   const double earthRadius = 6371000; // meters
  //   final double dLat = _toRadians(lat2 - lat1);
  //   final double dLon = _toRadians(lon2 - lon1);
  //   final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
  //       math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) *
  //       math.sin(dLon / 2) * math.sin(dLon / 2);
  //   final double c = 2 * math.asin(math.sqrt(a));
  //   return earthRadius * c;
  // }
  // double _toRadians(double degrees) => degrees * (math.pi / 180);

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image != null) {
        _addEvidence(
          type: 'image',
          filePath: image.path,
          fileName: image.name,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: AppTheme.warningColor,
          ),
        );
      }
    }
  }

  Future<void> _pickDocument() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        _addEvidence(
          type: 'document',
          filePath: result.files.single.path!,
          fileName: result.files.single.name,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking document: $e'),
            backgroundColor: AppTheme.warningColor,
          ),
        );
      }
    }
  }

  void _addEvidence({
    required String type,
    required String filePath,
    required String fileName,
  }) {
    setState(() {
      final evidence = Evidence(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        filePath: filePath,
        fileName: fileName,
        uploadedAt: DateTime.now(),
      );
      
      _currentAlert = _currentAlert.copyWith(
        evidence: [..._currentAlert.evidence, evidence],
      );
      
      final statusText = _currentAlert.status == AlertStatus.confirmed 
          ? 'Additional evidence' 
          : 'Evidence';
      
      _actionHistory.add(AlertAction(
        action: '$statusText uploaded: $fileName (${type.toUpperCase()})',
        timestamp: DateTime.now(),
        user: 'Officer John',
      ));
    });

    // Update parent
    if (widget.onAlertUpdated != null) {
      widget.onAlertUpdated!(_currentAlert);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$fileName uploaded successfully',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }




  void _showUploadOptions() {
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
              'Upload Evidence',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.photo_camera, color: AppTheme.primaryColor),
              ),
              title: const Text('Take Photo'),
              subtitle: const Text('Capture a photo with camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.photo_library, color: AppTheme.primaryColor),
              ),
              title: const Text('Choose from Gallery'),
              subtitle: const Text('Select an image from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.insert_drive_file, color: AppTheme.primaryColor),
              ),
              title: const Text('Upload Document'),
              subtitle: const Text('PDF, DOC, TXT files'),
              onTap: () {
                Navigator.pop(context);
                _pickDocument();
              },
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
    final isPending = _currentAlert.status == AlertStatus.pending;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert Details'),
        elevation: 0,
        actions: [
          // Offline indicator
          IconButton(
            icon: const Icon(Icons.cloud_off),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Offline mode - Changes will sync when online'),
                  backgroundColor: AppTheme.accentColor,
                ),
              );
            },
            tooltip: 'Offline Mode',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'history') {
                _showActionHistory();
              } else if (value == 'share') {
                _shareAlert();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'history',
                child: Row(
                  children: [
                    Icon(Icons.history, size: 20),
                    SizedBox(width: 12),
                    Text('View History'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 12),
                    Text('Share Alert'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final isWideScreen = maxWidth > 600;
          
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isVerySmallScreen ? 12 : (isWideScreen ? 24 : 16),
              vertical: isVerySmallScreen ? 12 : 16,
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Header Section
            Card(
              elevation: _currentAlert.status == AlertStatus.confirmed ? 2 : 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: _currentAlert.status == AlertStatus.confirmed
                    ? BorderSide(color: AppTheme.successColor, width: 2)
                    : BorderSide.none,
              ),
              child: Container(
                padding: EdgeInsets.all(isVerySmallScreen ? 14 : 18),
                decoration: BoxDecoration(
                  color: _currentAlert.status == AlertStatus.confirmed
                      ? Colors.white
                      : _currentAlert.status == AlertStatus.pending
                          ? Colors.green[50]!
                          : _statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Indicator
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _statusColor,
                            borderRadius: BorderRadius.circular(20),
                            border: _currentAlert.status == AlertStatus.confirmed
                                ? Border.all(
                                    color: AppTheme.successColor,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusIcon(),
                                color: _currentAlert.status == AlertStatus.confirmed
                                    ? AppTheme.successColor
                                    : _currentAlert.status == AlertStatus.pending
                                        ? Colors.white
                                        : Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _statusLabel,
                                style: TextStyle(
                                  color: _currentAlert.status == AlertStatus.confirmed
                                      ? AppTheme.successColor
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        // Elapsed Time
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGray,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                '$_elapsedTime ago',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isVerySmallScreen ? 12 : 16),
                    // Event Type
                    Row(
                      children: [
                        Container(
                          width: isVerySmallScreen ? 48 : 56,
                          height: isVerySmallScreen ? 48 : 56,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '8',
                              style: TextStyle(
                                fontSize: isVerySmallScreen ? 24 : 28,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentAlert.typeLabel,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Event ID: ${_currentAlert.id}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isVerySmallScreen ? 8 : 12),
                    // Timestamp
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, size: 18, color: AppTheme.textSecondary),
                          const SizedBox(width: 8),
                          Text(
                            'DETECTED ${_formatDate(_currentAlert.timestamp)} -- ${_formatTime(_currentAlert.timestamp)}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Alert Details Section
            Card(
              child: Padding(
                padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alert Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    SizedBox(height: isVerySmallScreen ? 12 : 16),
                    // Location
                    _buildDetailRow(
                      context,
                      Icons.location_on,
                      'Location',
                      _currentAlert.location,
                      _currentAlert.latitude != null && _currentAlert.longitude != null
                          ? '${_currentAlert.latitude}, ${_currentAlert.longitude}'
                          : null,
                      onTap: _currentAlert.latitude != null && _currentAlert.longitude != null
                          ? _viewMap
                          : null,
                    ),
                    SizedBox(height: isVerySmallScreen ? 12 : 16),
                    // Event Type
                    _buildDetailRow(
                      context,
                      _currentAlert.typeIcon,
                      'Event Type',
                      _currentAlert.typeLabel,
                      null,
                    ),
                    SizedBox(height: isVerySmallScreen ? 12 : 16),
                    // Description
                    if (_currentAlert.description != null)
                      _buildDetailRow(
                        context,
                        Icons.description,
                        'Description',
                        _currentAlert.description!,
                        null,
                      ),
                    SizedBox(height: isVerySmallScreen ? 12 : 16),
                  ],
                ),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Map View Section
            if (_currentAlert.latitude != null && _currentAlert.longitude != null)
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Location on Map',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          TextButton.icon(
                            onPressed: _viewMap,
                            icon: const Icon(Icons.open_in_full, size: 18),
                            label: const Text('View Full Map'),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: isVerySmallScreen ? 150 : (isSmallScreen ? 180 : 200),
                      margin: EdgeInsets.only(
                        left: isVerySmallScreen ? 12 : 16,
                        right: isVerySmallScreen ? 12 : 16,
                        bottom: isVerySmallScreen ? 12 : 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.lightGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: lat_lng.LatLng(
                              _currentAlert.latitude!,
                              _currentAlert.longitude!,
                            ),
                            initialZoom: 13,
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
                              markers: [
                                Marker(
                                  point: lat_lng.LatLng(
                                    _currentAlert.latitude!,
                                    _currentAlert.longitude!,
                                  ),
                                  width: 30,
                                  height: 30,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: _statusColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      _currentAlert.typeIcon,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Investigation Section for Pending Alerts
            if (isPending)
              Card(
                elevation: 2,
                color: AppTheme.accentColor.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: AppTheme.accentColor.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isVerySmallScreen ? 16 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.search,
                              color: AppTheme.accentColor,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Investigation Required',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.accentColor,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Please investigate this alert and provide evidence',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isVerySmallScreen ? 16 : 20),
                      // Quick Action Buttons
                      if (_currentAlert.latitude != null && _currentAlert.longitude != null)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _openDirections,
                            icon: const Icon(Icons.directions, size: 22),
                            label: const Text('Get Directions to Zone'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                vertical: isVerySmallScreen ? 14 : 16,
                                horizontal: 20,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      // Investigation Steps
                      _buildInvestigationStep(
                        context,
                        Icons.camera_alt,
                        'Add Evidence',
                        'Upload photos or documents as evidence',
                        _showUploadOptions,
                        _currentAlert.evidence.isNotEmpty,
                        isVerySmallScreen,
                        isRequired: true,
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      _buildInvestigationStep(
                        context,
                        Icons.note_add,
                        'Add Notes',
                        'Record your observations and findings',
                        () {
                          _notesController.clear();
                          showDialog(
                            context: context,
                            builder: (context) => _buildNotesDialog(context, isVerySmallScreen),
                          );
                        },
                        _investigationNotes.isNotEmpty,
                        isVerySmallScreen,
                        isRequired: true,
                      ),
                      SizedBox(height: isVerySmallScreen ? 16 : 20),
                      // Divider
                      Divider(
                        color: AppTheme.accentColor.withValues(alpha: 0.2),
                        thickness: 1,
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      // Verification Buttons
                      Text(
                        'After Investigation:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _canConfirmAlert() ? _markAsTrue : null,
                              icon: const Icon(Icons.check_circle, size: 20),
                              label: const Text('Confirm Alert'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.successColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  vertical: isVerySmallScreen ? 14 : 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                          SizedBox(width: isVerySmallScreen ? 8 : 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _canConfirmAlert() ? _markAsFalse : null,
                              icon: const Icon(Icons.cancel, size: 20),
                              label: const Text('False Alarm'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.warningColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  vertical: isVerySmallScreen ? 14 : 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Status Display for Confirmed/False Alarm (not for pending)
            if (!isPending && (_currentAlert.status == AlertStatus.confirmed || _currentAlert.status == AlertStatus.falseAlarm))
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: _currentAlert.status == AlertStatus.confirmed
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                    width: 2,
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(isVerySmallScreen ? 14 : 18),
                  decoration: BoxDecoration(
                    color: _currentAlert.status == AlertStatus.confirmed
                        ? Colors.white
                        : AppTheme.warningColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _currentAlert.status == AlertStatus.confirmed
                                  ? AppTheme.successColor.withValues(alpha: 0.2)
                                  : AppTheme.warningColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _currentAlert.status == AlertStatus.confirmed
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: _currentAlert.status == AlertStatus.confirmed
                                  ? AppTheme.successColor
                                  : AppTheme.warningColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentAlert.status == AlertStatus.confirmed
                                      ? 'Alert Confirmed'
                                      : 'Marked as False Alarm',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: _currentAlert.status == AlertStatus.confirmed
                                            ? AppTheme.successColor
                                            : AppTheme.warningColor,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _currentAlert.status == AlertStatus.confirmed
                                      ? 'This alert has been confirmed and verified'
                                      : 'This alert has been marked as a false alarm',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                    ],
                  ),
                ),
              ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // After confirm: Evidence & Notes (view + download only, no delete)
            if (!isPending && (_currentAlert.status == AlertStatus.confirmed || _currentAlert.status == AlertStatus.falseAlarm))
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.folder_special, color: AppTheme.primaryColor, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'Investigation Evidence & Notes',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      if (_currentAlert.evidence.isNotEmpty) ...[
                        Text(
                          'Evidence',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 8 : 12),
                        ..._currentAlert.evidence.map((evidence) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.lightGray,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    evidence.type == 'image'
                                        ? Icons.image
                                        : evidence.type == 'document'
                                            ? Icons.insert_drive_file
                                            : Icons.videocam,
                                    color: AppTheme.primaryColor,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        evidence.fileName,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Uploaded ${_formatDateTime(evidence.uploadedAt)}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppTheme.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.visibility, size: 22),
                                  onPressed: () => _viewEvidence(evidence),
                                  tooltip: 'View',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.download, size: 22),
                                  onPressed: () => _downloadEvidence(evidence),
                                  tooltip: 'Download',
                                ),
                              ],
                            ),
                          );
                        }),
                        SizedBox(height: isVerySmallScreen ? 12 : 16),
                      ],
                      if (_investigationNotes.isNotEmpty) ...[
                        Text(
                          'Notes',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 8 : 12),
                        OutlinedButton.icon(
                          onPressed: _downloadNotes,
                          icon: const Icon(Icons.download, size: 20),
                          label: const Text('Download notes as file'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryColor,
                            side: const BorderSide(color: AppTheme.primaryColor),
                          ),
                        ),
                        SizedBox(height: isVerySmallScreen ? 8 : 12),
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.35),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGray.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _investigationNotes.map((note) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_formatDateTime(note.timestamp)} — ${note.user}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppTheme.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(note.content, style: Theme.of(context).textTheme.bodyMedium),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                      if (_currentAlert.evidence.isEmpty && _investigationNotes.isEmpty)
                        Text(
                          'No evidence or notes for this investigation.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Notes/Comments Section (only when pending - for adding notes during investigation)
            if (isPending)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.note, color: AppTheme.primaryColor),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Investigation Notes',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isPending && _investigationNotes.isEmpty)
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => _buildNotesDialog(context, isVerySmallScreen),
                                );
                              },
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Add Notes'),
                            ),
                          // Notes cannot be edited or deleted once added, but can be appended
                          if (isPending && _investigationNotes.isNotEmpty)
                            TextButton.icon(
                              onPressed: () {
                                // Show dialog to add more notes (append mode)
                                showDialog(
                                  context: context,
                                  builder: (context) => _buildNotesDialog(context, isVerySmallScreen, appendMode: true),
                                );
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add More Notes'),
                            ),
                        ],
                      ),
                      SizedBox(height: isVerySmallScreen ? 12 : 16),
                      if (_investigationNotes.isNotEmpty)
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.4,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _investigationNotes.asMap().entries.map((entry) {
                                final index = entry.key;
                                final note = entry.value;
                                return Container(
                                  margin: EdgeInsets.only(bottom: index < _investigationNotes.length - 1 ? 12 : 0),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGray,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppTheme.primaryColor.withValues(alpha: 0.2),
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.note,
                                                size: 16,
                                                color: AppTheme.primaryColor,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _formatDateTime(note.timestamp),
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                      color: AppTheme.textSecondary,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            note.user,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: AppTheme.textSecondary,
                                                  fontSize: 11,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        note.content,
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        )
                      else
                        Text(
                          'No notes added yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // Event History Log
            Card(
              child: Padding(
                padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Event History',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        TextButton(
                          onPressed: _showActionHistory,
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    SizedBox(height: isVerySmallScreen ? 8 : 12),
                    ..._actionHistory.take(3).map((action) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 6, right: 12),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    action.action,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  Text(
                                    '${action.user} • ${_formatTime(action.timestamp)}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 12 : 16),

            // View Past Alerts
            Card(
              child: InkWell(
                onTap: () {
                  // Navigate to history filtered by location/type
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.history,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'View Past Alerts',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              'See similar events in this area',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    String? subtitle, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.primaryColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                  if (onTap != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Tap to view on map',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.primaryColor,
                            fontSize: 11,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right, size: 20, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showActionHistory() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Event History Log',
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
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _actionHistory.length,
                itemBuilder: (context, index) {
                  final action = _actionHistory[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                      child: Icon(
                        _getActionIcon(action.action),
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                    ),
                    title: Text(action.action),
                    subtitle: Text(
                      '${action.user} • ${_formatDateTime(action.timestamp)}',
                    ),
                    trailing: Text(
                      _formatTime(action.timestamp),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _viewEvidence(Evidence evidence) {
    if (evidence.type == 'image') {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(evidence.fileName),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Expanded(
                child: Image.file(
                  File(evidence.filePath),
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Document: ${evidence.fileName}'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    }
  }

  Future<void> _downloadEvidence(Evidence evidence) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final saveDir = Directory('${dir.path}/WildGuard/Evidence');
      if (!await saveDir.exists()) await saveDir.create(recursive: true);
      final source = File(evidence.filePath);
      if (!await source.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File not found'), backgroundColor: AppTheme.warningColor),
          );
        }
        return;
      }
      final dest = File('${saveDir.path}/${evidence.fileName}');
      await source.copy(dest.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to ${saveDir.path}'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e'), backgroundColor: AppTheme.warningColor),
        );
      }
    }
  }

  Future<void> _downloadNotes() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final saveDir = Directory('${dir.path}/WildGuard/Notes');
      if (!await saveDir.exists()) await saveDir.create(recursive: true);
      final fileName = 'investigation_notes_${_currentAlert.id}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final file = File('${saveDir.path}/$fileName');
      final buffer = StringBuffer();
      buffer.writeln('Investigation Notes - Alert ${_currentAlert.id}');
      buffer.writeln('Location: ${_currentAlert.location}');
      buffer.writeln('Date: ${_formatDateTime(DateTime.now())}');
      buffer.writeln('');
      for (var note in _investigationNotes) {
        buffer.writeln('${_formatDateTime(note.timestamp)} - ${note.user}');
        buffer.writeln(note.content);
        buffer.writeln('');
      }
      await file.writeAsString(buffer.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Notes saved to ${saveDir.path}'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e'), backgroundColor: AppTheme.warningColor),
        );
      }
    }
  }

  IconData _getStatusIcon() {
    switch (_currentAlert.status) {
      case AlertStatus.confirmed:
        return Icons.check_circle;
      case AlertStatus.pending:
        return Icons.pending;
      case AlertStatus.falseAlarm:
        return Icons.cancel;
    }
  }

  IconData _getActionIcon(String action) {
    if (action.contains('True')) return Icons.check_circle;
    if (action.contains('False')) return Icons.cancel;
    if (action.contains('Reported')) return Icons.report;
    if (action.contains('Notified')) return Icons.notifications;
    if (action.contains('Escalated')) return Icons.trending_up;
    if (action.contains('Note')) return Icons.note;
    return Icons.history;
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour;
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  String _formatDate(DateTime timestamp) {
    final now = DateTime.now();
    if (timestamp.year == now.year &&
        timestamp.month == now.month &&
        timestamp.day == now.day) {
      return 'Today';
    } else if (timestamp.year == now.year &&
        timestamp.month == now.month &&
        timestamp.day == now.day - 1) {
      return 'Yesterday';
    }
    return DateFormat('MMM d, yyyy').format(timestamp);
  }

  String _formatDateTime(DateTime timestamp) {
    return DateFormat('MMM d, yyyy • h:mm a').format(timestamp);
  }


  Widget _buildInvestigationStep(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
    bool isCompleted,
    bool isVerySmallScreen, {
    bool isRequired = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
        decoration: BoxDecoration(
          color: isCompleted
              ? AppTheme.successColor.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted
                ? AppTheme.successColor.withValues(alpha: 0.3)
                : AppTheme.lightGray,
            width: isCompleted ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.successColor.withValues(alpha: 0.2)
                    : AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isCompleted ? AppTheme.successColor : AppTheme.primaryColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Text(
                                              title,
                                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    color: isCompleted
                                                        ? AppTheme.successColor
                                                        : AppTheme.textPrimary,
                                                  ),
                                            ),
                                            if (isRequired && !isCompleted) ...[
                                              const SizedBox(width: 4),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppTheme.warningColor,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: const Text(
                                                  'Required',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (isCompleted)
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: AppTheme.successColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 14,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesDialog(BuildContext context, bool isVerySmallScreen, {bool appendMode = false}) {
    final notesController = TextEditingController();
    final List<String> attachedDocuments = [];
    final bool hasExistingNotes = _investigationNotes.isNotEmpty;
    
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(appendMode ? Icons.note_add : Icons.note_add, color: AppTheme.primaryColor),
              const SizedBox(width: 12),
              Expanded(child: Text(appendMode ? 'Add More Notes' : 'Investigation Notes')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!appendMode)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.warningColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.warningColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Investigation notes are required before confirming the alert. Notes cannot be deleted once added.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.warningColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Add additional notes. Existing notes cannot be deleted or modified.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (appendMode && hasExistingNotes) ...[
                  SizedBox(height: isVerySmallScreen ? 12 : 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.lightGray,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Existing Notes (${_investigationNotes.length}):',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ..._investigationNotes.map((note) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDateTime(note.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textSecondary,
                                        fontSize: 10,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  note.content.length > 100 
                                      ? '${note.content.substring(0, 100)}...' 
                                      : note.content,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: isVerySmallScreen ? 16 : 20),
                Text(
                  appendMode
                      ? 'Add additional observations or findings:'
                      : 'Record your observations, findings, and any relevant information about this alert:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                SizedBox(height: isVerySmallScreen ? 12 : 16),
                // Attach Document Button
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        final FilePickerResult? result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
                        );

                        if (result != null && result.files.single.path != null) {
                          setDialogState(() {
                            attachedDocuments.add(result.files.single.path!);
                          });
                          // Also add as evidence immediately
                          _addEvidence(
                            type: 'document',
                            filePath: result.files.single.path!,
                            fileName: result.files.single.name,
                          );
                        }
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text('Error picking document: $e'),
                            backgroundColor: AppTheme.warningColor,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.attach_file, size: 18),
                    label: const Text('Attach Document'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                // Show attached documents
                if (attachedDocuments.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.successColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, 
                              color: AppTheme.successColor, 
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${attachedDocuments.length} document(s) attached',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                TextField(
                  controller: notesController,
                  maxLines: 8,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Enter your investigation notes...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.description),
                    filled: true,
                    fillColor: AppTheme.lightGray,
                    suffixText: '${notesController.text.length} chars',
                    suffixStyle: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  onChanged: (value) {
                    setDialogState(() {});
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: notesController.text.trim().isEmpty
                  ? null
                  : () {
                      setState(() {
                        // Add new note as a separate entry with timestamp
                        final newNote = InvestigationNote(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          content: notesController.text.trim(),
                          timestamp: DateTime.now(),
                          user: 'Officer John',
                        );
                        _investigationNotes.add(newNote);
                        
                        // Update notes controller for backward compatibility (combine all notes)
                        _notesController.text = _investigationNotes
                            .map((note) => '${_formatDateTime(note.timestamp)} - ${note.content}')
                            .join('\n\n');
                        
                        _actionHistory.add(AlertAction(
                          action: appendMode
                              ? 'Additional investigation notes added'
                              : 'Investigation notes added',
                          timestamp: DateTime.now(),
                          user: 'Officer John',
                        ));
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.white, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  appendMode
                                      ? (attachedDocuments.isNotEmpty
                                          ? 'Additional notes and ${attachedDocuments.length} document(s) saved successfully'
                                          : 'Additional notes saved successfully')
                                      : (attachedDocuments.isNotEmpty
                                          ? 'Notes and ${attachedDocuments.length} document(s) saved successfully'
                                          : 'Notes saved successfully'),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppTheme.successColor,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Save Notes'),
            ),
          ],
        );
      },
    );
  }
}

class AlertAction {
  final String action;
  final DateTime timestamp;
  final String user;

  AlertAction({
    required this.action,
    required this.timestamp,
    required this.user,
  });
}
