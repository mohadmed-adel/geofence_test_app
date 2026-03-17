import 'package:flutter/material.dart';
import 'package:flutter_background_geolocation/flutter_background_geolocation.dart'
    as bg;
import 'package:shared_preferences/shared_preferences.dart';

import '../geofence_config.dart';
import '../notification_helper.dart';

const _kLatKey = 'test_geofence_lat';
const _kLngKey = 'test_geofence_lng';
const _kRadiusKey = 'test_geofence_radius';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _latController = TextEditingController(text: '30.058539');
  final _lngController = TextEditingController(text: '31.345868');
  final _radiusController = TextEditingController(text: '200');

  bool _isLoading = false;
  bool _isRunning = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _loadState();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getString(_kLatKey);
    final lng = prefs.getString(_kLngKey);
    final radius = prefs.getString(_kRadiusKey);
    if (lat != null) _latController.text = lat;
    if (lng != null) _lngController.text = lng;
    if (radius != null) _radiusController.text = radius;
  }

  Future<void> _loadState() async {
    try {
      final state = await bg.BackgroundGeolocation.state;
      setState(() => _isRunning = state.enabled);
    } catch (_) {}
  }

  Future<void> _saveAndStart() async {
    final lat = double.tryParse(_latController.text.trim());
    final lng = double.tryParse(_lngController.text.trim());
    final radius = double.tryParse(_radiusController.text.trim());

    if (lat == null || lng == null || radius == null || radius <= 0) {
      setState(() => _status = 'Enter valid values: lat, lng, radius');
      return;
    }

    setState(() {
      _isLoading = true;
      _status = '';
    });

    try {
      await NotificationHelper.init();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLatKey, _latController.text.trim());
      await prefs.setString(_kLngKey, _lngController.text.trim());
      await prefs.setString(_kRadiusKey, _radiusController.text.trim());

      await configureBackgroundGeolocation();

      await bg.BackgroundGeolocation.removeGeofences();
      await bg.BackgroundGeolocation.addGeofence(
        bg.Geofence(
          identifier: 'test_geofence_1',
          latitude: lat,
          longitude: lng,
          radius: radius,
          notifyOnEntry: true,
          notifyOnExit: true,
          notifyOnDwell: false,
        ),
      );

      await bg.BackgroundGeolocation.start();

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRunning = true;
          _status =
              'Running — enter/exit the circle to test (even with the app closed).';
        });
      }

      bg.BackgroundGeolocation.onGeofence((event) async {
        await NotificationHelper.show(
          id: 1001,
          title: event.action == 'ENTER' ? 'Geofence entered' : 'Geofence exited',
          body: '${event.identifier} - ${event.action}',
        );
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _status = 'Error: $e';
        });
      }
    }
  }

  Future<void> _stop() async {
    setState(() => _isLoading = true);
    try {
      await bg.BackgroundGeolocation.stop();
      await bg.BackgroundGeolocation.removeGeofences();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isRunning = false;
          _status = 'Stopped';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _status = 'Error: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geofence Test'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter the geofence center and radius (meters)',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _latController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Latitude',
                  border: OutlineInputBorder(),
                  hintText: 'Example: 30.058539',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _lngController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Longitude',
                  border: OutlineInputBorder(),
                  hintText: 'Example: 31.345868',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _radiusController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Radius (meters)',
                  border: OutlineInputBorder(),
                  hintText: 'Example: 200',
                ),
              ),
              const SizedBox(height: 32),
              if (_status.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _status,
                    style: TextStyle(
                      color: _status.startsWith('Error') ? Colors.red : null,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (_isRunning)
                FilledButton.icon(
                  onPressed: _isLoading ? null : _stop,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.stop),
                  label: Text(_isLoading ? 'Stopping...' : 'Stop tracking'),
                )
              else
                FilledButton.icon(
                  onPressed: _isLoading ? null : _saveAndStart,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(_isLoading ? 'Starting...' : 'Save & start'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
