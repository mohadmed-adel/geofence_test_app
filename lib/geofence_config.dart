import 'package:flutter/foundation.dart';
import 'package:flutter_background_geolocation/flutter_background_geolocation.dart'
    as bg;

/// Same config as AicTime app for testing background geofence in terminated state.
Future<void> configureBackgroundGeolocation() async {
  await bg.BackgroundGeolocation.ready(
    bg.Config(
      geolocation: const bg.GeoConfig(
        locationAuthorizationRequest: 'Always',
        disableLocationAuthorizationAlert: false,
        desiredAccuracy: bg.DesiredAccuracy.high,
        distanceFilter: 50,
        disableElasticity: true,
        geofenceModeHighAccuracy: true,
        showsBackgroundLocationIndicator: true,
        pausesLocationUpdatesAutomatically: false,
        stationaryRadius: 25,
        locationUpdateInterval: 600000,
      ),
      app: const bg.AppConfig(
        stopOnTerminate: false,
        startOnBoot: true,
        preventSuspend: true,
        enableHeadless: true,
        schedule: [],
        heartbeatInterval: 60,
      ),
      http: bg.HttpConfig(autoSync: false),
      logger: bg.LoggerConfig(
        debug: kDebugMode,
        logLevel: bg.LogLevel.verbose,
      ),
      activity: const bg.ActivityConfig(
        disableMotionActivityUpdates: false,
        stopOnStationary: false,
      ),
      isMoving: true,
      foregroundService: true,
      notification: bg.Notification(
        smallIcon: '@mipmap/ic_launcher',
        largeIcon: '@mipmap/ic_launcher',
        title: 'Geofence Test',
        text: 'Location tracking',
        channelId: 'geofence_test_channel',
        channelName: 'Geofence Test',
      ),
    ),
  );
}
