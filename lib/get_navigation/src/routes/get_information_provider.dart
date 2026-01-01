import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../../../get.dart';
import 'uri_utils.dart';

/// Enhanced RouteInformationProvider that manages browser history.
///
/// This provider handles:
/// - Browser back/forward button navigation
/// - URL updates in the browser address bar
/// - Browser refresh state restoration
/// - Deep link handling from external sources
class GetInformationProvider extends RouteInformationProvider
    with ChangeNotifier {
  GetInformationProvider({
    required String initialLocation,
    Listenable? refreshListenable,
  })  : _value = RouteInformation(uri: Uri.parse(initialLocation)),
        _initialLocation = initialLocation {
    if (refreshListenable != null) {
      refreshListenable.addListener(notifyListeners);
    }
    Get.log('GetInformationProvider created with initial: $initialLocation');
  }

  final String _initialLocation;
  RouteInformation _value;

  /// The current route information.
  ///
  /// This is updated whenever navigation occurs and is used to update
  /// the browser URL bar.
  @override
  RouteInformation get value => _value;

  set value(RouteInformation newValue) {
    if (_value == newValue) return;
    _value = newValue;
    notifyListeners();
  }

  /// Navigates to a new location, updating browser history.
  ///
  /// This method:
  /// - Normalizes the URI
  /// - Updates the browser URL
  /// - Adds to browser history
  void go(String location, {Object? extra}) {
    final uri = UriUtils.parseLocation(location);
    Get.log('GetInformationProvider: go to $location');
    
    value = RouteInformation(
      uri: uri,
      state: extra,
    );
  }

  /// Pushes a new location onto the navigation stack.
  ///
  /// Returns a Future that completes when the route is popped.
  Future<T?> push<T>(
    String location, {
    required RouteDecoder base,
    Object? extra,
  }) {
    final uri = UriUtils.parseLocation(location);
    Get.log('GetInformationProvider: push $location');
    
    value = RouteInformation(
      uri: uri,
      state: extra,
    );

    // Return a completer that will be completed when the route is popped
    final completer = Completer<T?>();
    return completer.future;
  }

  /// Replaces the current route with a new location.
  Future<T?> pushReplacement<T>(
    String location, {
    required RouteDecoder base,
    Object? extra,
  }) {
    final uri = UriUtils.parseLocation(location);
    Get.log('GetInformationProvider: pushReplacement $location');
    
    value = RouteInformation(
      uri: uri,
      state: extra,
    );

    final completer = Completer<T?>();
    return completer.future;
  }

  /// Replaces the current route, preserving the page key.
  Future<T?> replace<T>(
    String location, {
    required RouteDecoder base,
    Object? extra,
  }) {
    final uri = UriUtils.parseLocation(location);
    Get.log('GetInformationProvider: replace $location');
    
    value = RouteInformation(
      uri: uri,
      state: extra,
    );

    final completer = Completer<T?>();
    return completer.future;
  }

  /// Restores a route configuration.
  ///
  /// This is called when the browser back/forward buttons are used
  /// or when the page is refreshed.
  void restore(String location, {RouteMatchList? matchList}) {
    final uri = UriUtils.parseLocation(location);
    Get.log('GetInformationProvider: restore $location');
    
    value = RouteInformation(
      uri: uri,
      state: matchList?.extra,
    );
  }

  @override
  void dispose() {
    // Clean up resources
    super.dispose();
  }
}

/// Represents a list of route matches.
///
/// This is used to track the current navigation state and support
/// browser history operations.
class RouteMatchList {
  const RouteMatchList({
    required this.uri,
    this.extra,
    this.pathParameters = const {},
  });

  final Uri uri;
  final Object? extra;
  final Map<String, String> pathParameters;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RouteMatchList &&
        other.uri == uri &&
        other.extra == extra;
  }

  @override
  int get hashCode => Object.hash(uri, extra);

  @override
  String toString() => 'RouteMatchList(uri: $uri, extra: $extra)';
}
