import 'dart:async';
import 'package:flutter/widgets.dart';
import '../../../route_manager.dart';
import 'uri_utils.dart';

/// Exception thrown when a redirect loop is detected.
class RedirectLoopException implements Exception {
  const RedirectLoopException(this.message, this.redirectHistory);

  final String message;
  final List<String> redirectHistory;

  @override
  String toString() => 'RedirectLoopException: $message\nHistory: ${redirectHistory.join(' => ')}';
}

/// Exception thrown when redirect limit is exceeded.
class RedirectLimitException implements Exception {
  const RedirectLimitException(this.message, this.redirectHistory);

  final String message;
  final List<String> redirectHistory;

  @override
  String toString() => 'RedirectLimitException: $message\nHistory: ${redirectHistory.join(' => ')}';
}

/// Manages redirect logic with loop detection and limit enforcement.
class RedirectManager {
  /// The maximum number of consecutive redirects allowed.
  final int redirectLimit;

  /// History of redirects for the current navigation.
  final List<String> _redirectHistory = [];

  RedirectManager({this.redirectLimit = 5});

  /// Gets the current redirect history.
  List<String> get redirectHistory => List.unmodifiable(_redirectHistory);

  /// Clears the redirect history.
  void clearHistory() {
    _redirectHistory.clear();
  }

  /// Adds a redirect to the history and validates it.
  ///
  /// Throws [RedirectLoopException] if a loop is detected.
  /// Throws [RedirectLimitException] if the limit is exceeded.
  void addRedirect(String location) {
    // Normalize the location
    final normalizedLocation = UriUtils.parseLocation(location).toString();

    // Check for redirect loop
    if (_redirectHistory.contains(normalizedLocation)) {
      throw RedirectLoopException(
        'Redirect loop detected',
        [..._redirectHistory, normalizedLocation],
      );
    }

    // Check redirect limit
    if (_redirectHistory.length >= redirectLimit) {
      throw RedirectLimitException(
        'Too many redirects (limit: $redirectLimit)',
        [..._redirectHistory, normalizedLocation],
      );
    }

    _redirectHistory.add(normalizedLocation);
  }

  /// Processes a redirect callback and returns the redirect location.
  ///
  /// Returns null if no redirect should occur.
  Future<String?> processRedirect(
    BuildContext context,
    RouteDecoder decoder,
    FutureOr<String?> Function(BuildContext, RouteDecoder) redirectCallback,
  ) async {
    try {
      final result = redirectCallback(context, decoder);
      if (result is Future<String?>) {
        return await result;
      }
      return result;
    } catch (e) {
      Get.log('Error during redirect: $e');
      rethrow;
    }
  }

  /// Applies redirects recursively until no more redirects occur.
  ///
  /// Returns the final [RouteDecoder] after all redirects are applied.
  Future<RouteDecoder> applyRedirects(
    BuildContext context,
    RouteDecoder initialDecoder,
    FutureOr<String?> Function(BuildContext, RouteDecoder)? redirectCallback,
  ) async {
    if (redirectCallback == null) {
      return initialDecoder;
    }

    var currentDecoder = initialDecoder;
    var currentLocation = currentDecoder.pageSettings?.name ?? '/';

    while (true) {
      final redirectLocation = await processRedirect(
        context,
        currentDecoder,
        redirectCallback,
      );

      // No redirect needed
      if (redirectLocation == null || redirectLocation == currentLocation) {
        break;
      }

      // Add to history and check for loops/limits
      addRedirect(redirectLocation);

      // Parse the new location and create a new decoder
      // This would need to be integrated with the actual route matching logic
      currentLocation = redirectLocation;
      
      // Note: In a real implementation, you'd need to match the route here
      // For now, we'll return the current decoder
      // This is a placeholder that should be integrated with GetDelegate
      break;
    }

    return currentDecoder;
  }

  /// Formats the redirect history as a string.
  String formatHistory() {
    if (_redirectHistory.isEmpty) {
      return 'No redirects';
    }
    return _redirectHistory.join(' => ');
  }
}
