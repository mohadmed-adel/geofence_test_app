import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_background_geolocation/flutter_background_geolocation.dart'
    as bg;

import 'notification_helper.dart';

/// Headless task: only show notifications (no API, no Firebase).
/// Called by the plugin when app is terminated.
@pragma('vm:entry-point')
Future<void> backgroundGeolocationHeadlessTask(
    bg.HeadlessEvent headlessEvent) async {
  try {
    debugPrint(
        '[GeofenceTest] Headless: ${headlessEvent.name} - ${Platform.isIOS ? "iOS" : "Android"} terminated');

    await NotificationHelper.init();

    switch (headlessEvent.name) {
      case bg.Event.GEOFENCE:
        final event = headlessEvent.event as bg.GeofenceEvent;
        final action = event.action; // ENTER or EXIT
        final id = event.identifier;
        await NotificationHelper.show(
          id: 2000,
          title: action == 'ENTER' ? 'Geofence ENTER' : 'Geofence EXIT',
          body: 'Geofence: $id - $action at ${DateTime.now()}',
        );
        break;

      case bg.Event.LOCATION:
        final location = headlessEvent.event as bg.Location;
        final lat = location.coords.latitude;
        final lng = location.coords.longitude;
        await NotificationHelper.show(
          id: 2001,
          title: 'Location (terminated)',
          body: 'Lat: ${lat.toStringAsFixed(5)}, Lng: ${lng.toStringAsFixed(5)}',
        );
        break;

      case bg.Event.PROVIDERCHANGE:
        final providerEvent = headlessEvent.event as bg.ProviderChangeEvent;
        await NotificationHelper.show(
          id: 2002,
          title: 'Provider change',
          body: 'GPS: ${providerEvent.gps}',
        );
        break;

      default:
        debugPrint('[GeofenceTest] Headless unhandled: ${headlessEvent.name}');
    }
  } catch (e) {
    debugPrint('[GeofenceTest] Headless error: $e');
  }
}
