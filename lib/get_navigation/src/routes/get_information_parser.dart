import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../get.dart';
import 'uri_utils.dart';

/// Enhanced RouteInformationParser that supports browser refresh and deep linking.
///
/// This parser handles:
/// - Browser refresh on any route
/// - Deep linking from external sources
/// - Browser back/forward navigation
/// - URI normalization for consistency
class GetInformationParser extends RouteInformationParser<RouteDecoder> {
  factory GetInformationParser.createInformationParser({
    String initialRoute = '/',
    bool enableDeepLinking = true,
  }) {
    return GetInformationParser(
      initialRoute: initialRoute,
      enableDeepLinking: enableDeepLinking,
    );
  }

  final String initialRoute;
  final bool enableDeepLinking;

  GetInformationParser({
    required this.initialRoute,
    this.enableDeepLinking = true,
  }) {
    Get.log(
        'GetInformationParser is created with deep linking: $enableDeepLinking');
  }

  @override
  SynchronousFuture<RouteDecoder> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    // Get the URI from route information (supports browser refresh)
    final uri = routeInformation.uri;
    
    // Normalize the URI to ensure consistent handling
    final normalizedUri = UriUtils.normalizeUri(uri);
    var location = normalizedUri.toString();

    Get.log('GetInformationParser: parsing route: $location');

    // Handle empty location
    if (location.isEmpty) {
      location = initialRoute;
      Get.log('GetInformationParser: empty location, using initial: $location');
    }

    // Only validate routes if GetX is initialized
    // On browser refresh, we want to preserve the URL even if GetX isn't ready yet
    try {
      final delegate = Get.rootController.rootDelegate;

      // Handle root route - check if '/' page exists
      if (location == '/') {
        if (!delegate.registeredRoutes.any((element) => element.name == '/')) {
          location = initialRoute;
          Get.log(
              'GetInformationParser: no root route found, using initial: $location');
        }
      }
      // Validate other routes if deep linking is enabled
      else if (enableDeepLinking) {
        final routeExists = delegate.registeredRoutes
            .any((element) => _matchesRoute(element.name, location));

        if (!routeExists) {
          Get.log(
              'GetInformationParser: route not found: $location, redirecting to initial');
          location = initialRoute;
        }
      }
    } catch (e) {
      // GetX not initialized yet (e.g., during app startup or browser refresh)
      // Preserve the location from the URL - it will be validated when GetX is ready
      Get.log(
          'GetInformationParser: GetX not initialized, preserving location: $location');
    }

    Get.log('GetInformationParser: final route location: $location');

    // Create RouteDecoder with the location
    // This preserves query parameters and fragments for browser refresh
    return SynchronousFuture(RouteDecoder.fromRoute(location));
  }

  @override
  RouteInformation restoreRouteInformation(RouteDecoder configuration) {
    // Restore route information for browser history
    final name = configuration.pageSettings?.name ?? initialRoute;
    final uri = Uri.tryParse(name) ?? Uri.parse(initialRoute);

    Get.log('GetInformationParser: restoring route: ${uri.toString()}');

    return RouteInformation(
      uri: uri,
      state: configuration.pageSettings?.arguments,
    );
  }

  /// Checks if a route pattern matches the given location.
  bool _matchesRoute(String routeName, String location) {
    // Strip query parameters and fragments from location for matching
    final locationPath = location.split('?').first.split('#').first;

    // Exact match
    if (routeName == locationPath) return true;

    // Check if it's a parameterized route
    final routeSegments =
        routeName.split('/').where((s) => s.isNotEmpty).toList();
    final locationSegments =
        locationPath.split('/').where((s) => s.isNotEmpty).toList();

    if (routeSegments.length != locationSegments.length) return false;

    for (var i = 0; i < routeSegments.length; i++) {
      final routeSegment = routeSegments[i];
      final locationSegment = locationSegments[i];

      // If it's a parameter (starts with :), it matches any value
      if (routeSegment.startsWith(':')) continue;

      // Otherwise, it must match exactly
      if (routeSegment != locationSegment) return false;
    }

    return true;
  }
}
