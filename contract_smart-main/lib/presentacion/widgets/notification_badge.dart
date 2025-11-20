import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../datos/reverb_service.dart';
import '../../datos/notification_service.dart';

class NotificationBadge extends StatefulWidget {
  const NotificationBadge({Key? key}) : super(key: key);

  @override
  State<NotificationBadge> createState() => _NotificationBadgeState();
}

class _NotificationBadgeState extends State<NotificationBadge> {
  int _unreadCount = 0;
  late ReverbService _reverbService;
  late NotificationService _notificationService;
  final List<StreamSubscription> _subscriptions = [];
  static const String _kUnreadCountKey = 'notification_unread_count';

  @override
  void initState() {
    super.initState();
    _reverbService = Provider.of<ReverbService>(context, listen: false);
    _notificationService = NotificationService();

    // Cargar contador persistente
    _loadUnreadCount();

    // Registrar callback para nuevas notificaciones
    _notificationService.setNotificationCallback(
      ({required int id, required String title, required String body, required String payload}) {
        print('🔔 [NotificationBadge] Nueva notificación recibida: $title');
        _incrementUnreadCount();
      },
    );

    // Listen to contract generation events (respaldo)
    _subscriptions.add(_reverbService.onContractGenerated.listen((_) {
      _incrementUnreadCount();
    }));

    // Listen to payment received events (respaldo)
    _subscriptions.add(_reverbService.onPaymentReceived.listen((_) {
      _incrementUnreadCount();
    }));

    // Listen to request status changed events (respaldo)
    _subscriptions.add(_reverbService.onRequestStatusChanged.listen((_) {
      _incrementUnreadCount();
    }));
  }

  Future<void> _loadUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCount = prefs.getInt(_kUnreadCountKey) ?? 0;
      if (mounted) {
        setState(() {
          _unreadCount = savedCount;
        });
        print('📊 [NotificationBadge] Contador cargado: $_unreadCount');
      }
    } catch (e) {
      print('❌ [NotificationBadge] Error cargando contador: $e');
    }
  }

  Future<void> _saveUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kUnreadCountKey, _unreadCount);
      print('💾 [NotificationBadge] Contador guardado: $_unreadCount');
    } catch (e) {
      print('❌ [NotificationBadge] Error guardando contador: $e');
    }
  }

  @override
  void dispose() {
    // Cancel all subscriptions
    for (var subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _incrementUnreadCount() {
    setState(() {
      _unreadCount++;
    });
    _saveUnreadCount();
    print('🔔 [NotificationBadge] Contador incrementado: $_unreadCount');
  }

  void _resetUnreadCount() {
    setState(() {
      _unreadCount = 0;
    });
    _saveUnreadCount();
    print('🧹 [NotificationBadge] Contador reseteado');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () {
            _resetUnreadCount();
            Navigator.pushNamed(context, '/notifications');
          },
          tooltip: 'Notificaciones',
        ),
        if (_unreadCount > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                _unreadCount > 9 ? '9+' : _unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
