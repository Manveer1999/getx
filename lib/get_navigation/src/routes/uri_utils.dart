import 'dart:core';

/// Utilities for URI handling and normalization in GetX navigation.
class UriUtils {
  /// Normalizes a URI by ensuring it has a valid path and removing trailing slashes.
  ///
  /// - If the URI has an empty path, it's replaced with '/'.
  /// - If the path is longer than 1 character and ends with '/', the trailing slash is removed.
  static Uri normalizeUri(Uri uri) {
    if (uri.hasEmptyPath) {
      return uri.replace(path: '/');
    } else if (uri.path.length > 1 && uri.path.endsWith('/')) {
      return uri.replace(path: uri.path.substring(0, uri.path.length - 1));
    }
    return uri;
  }

  /// Parses and normalizes a location string into a URI.
  static Uri parseLocation(String location) {
    return normalizeUri(Uri.parse(location));
  }

  /// Concatenates two paths, ensuring proper formatting.
  ///
  /// - Handles leading and trailing slashes correctly.
  /// - Returns a properly formatted path string.
  static String concatenatePaths(String parent, String child) {
    if (child.isEmpty) {
      return parent;
    }

    // Remove trailing slash from parent if present
    if (parent.endsWith('/') && parent.length > 1) {
      parent = parent.substring(0, parent.length - 1);
    }

    // Ensure child starts with / if parent doesn't end with it
    if (!child.startsWith('/')) {
      child = '/$child';
    }

    // If parent is empty or just '/', return child
    if (parent.isEmpty || parent == '/') {
      return child;
    }

    return '$parent$child';
  }

  /// Checks if a path matches a pattern with parameters.
  ///
  /// Extracts path parameters from the URL based on the pattern.
  static bool matchPath(
    String path,
    String pattern,
    Map<String, String> parameters, {
    bool caseSensitive = true,
  }) {
    final patternSegments = pattern.split('/').where((s) => s.isNotEmpty).toList();
    final pathSegments = path.split('/').where((s) => s.isNotEmpty).toList();

    if (patternSegments.length != pathSegments.length) {
      return false;
    }

    for (var i = 0; i < patternSegments.length; i++) {
      final patternSegment = patternSegments[i];
      final pathSegment = pathSegments[i];

      if (patternSegment.startsWith(':')) {
        // This is a parameter
        final paramName = patternSegment.substring(1);
        parameters[paramName] = Uri.decodeComponent(pathSegment);
      } else {
        // This is a literal segment
        final matches = caseSensitive
            ? patternSegment == pathSegment
            : patternSegment.toLowerCase() == pathSegment.toLowerCase();
        if (!matches) {
          return false;
        }
      }
    }

    return true;
  }

  /// Builds a path from a pattern by replacing parameters.
  static String buildPath(String pattern, Map<String, String> parameters) {
    var result = pattern;
    parameters.forEach((key, value) {
      result = result.replaceAll(':$key', Uri.encodeComponent(value));
    });
    return result;
  }

  /// Validates that a URI path is properly formatted.
  static bool isValidPath(String path) {
    if (path.isEmpty) return false;
    if (!path.startsWith('/')) return false;
    if (path.length > 1 && path.endsWith('/')) return false;
    return true;
  }
}
