import 'package:flutter/widgets.dart';
import '../../../route_manager.dart';

/// Base class for shell routes that provide nested navigation.
abstract class ShellRouteBase {
  const ShellRouteBase({
    required this.routes,
    this.navigatorKey,
  });

  /// The routes that are nested under this shell route.
  final List<GetPage> routes;

  /// The navigator key for this shell route's navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Builds the shell widget that wraps the child navigator.
  Widget buildShell(BuildContext context, Widget child);
}

/// A shell route that provides a nested navigation structure.
///
/// Shell routes allow you to create layouts that persist across multiple routes,
/// such as a bottom navigation bar or a sidebar that remains visible while
/// the content area changes.
class ShellRoute extends ShellRouteBase {
  ShellRoute({
    required this.builder,
    required super.routes,
    super.navigatorKey,
    this.observers,
    this.restorationScopeId,
  });

  /// Builds the shell widget with the nested navigator as a child.
  final Widget Function(BuildContext context, Widget child) builder;

  /// Navigator observers for the nested navigator.
  final List<NavigatorObserver>? observers;

  /// Restoration scope ID for state restoration.
  final String? restorationScopeId;

  @override
  Widget buildShell(BuildContext context, Widget child) {
    return builder(context, child);
  }
}

/// A stateful shell route that maintains separate navigation stacks for multiple branches.
///
/// This is useful for implementing tab-based navigation where each tab has its own
/// navigation stack that is preserved when switching between tabs.
class StatefulShellRoute extends ShellRouteBase {
  StatefulShellRoute({
    required this.branches,
    required this.builder,
    super.navigatorKey,
  }) : super(routes: _flattenBranchRoutes(branches));

  /// The branches of this stateful shell route.
  final List<StatefulShellBranch> branches;

  /// Builds the shell widget with access to the current branch index.
  final Widget Function(
    BuildContext context,
    int currentIndex,
    Widget child,
  ) builder;

  static List<GetPage> _flattenBranchRoutes(List<StatefulShellBranch> branches) {
    return branches.expand((branch) => branch.routes).toList();
  }

  @override
  Widget buildShell(BuildContext context, Widget child) {
    // This would need integration with a state management solution
    // to track the current branch index
    return builder(context, 0, child);
  }
}

/// A branch of a [StatefulShellRoute].
///
/// Each branch has its own navigation stack and navigator key.
class StatefulShellBranch {
  const StatefulShellBranch({
    required this.routes,
    this.navigatorKey,
    this.initialLocation,
    this.restorationScopeId,
  });

  /// The routes in this branch.
  final List<GetPage> routes;

  /// The navigator key for this branch's navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The initial location for this branch.
  ///
  /// If not provided, the first route in [routes] will be used.
  final String? initialLocation;

  /// Restoration scope ID for state restoration.
  final String? restorationScopeId;

  /// Gets the default route for this branch.
  GetPage? get defaultRoute => routes.isNotEmpty ? routes.first : null;
}

/// Configuration for shell route matching.
class ShellRouteMatch {
  const ShellRouteMatch({
    required this.shellRoute,
    required this.matches,
    required this.navigatorKey,
  });

  /// The shell route that was matched.
  final ShellRouteBase shellRoute;

  /// The nested route matches within this shell.
  final List<RouteDecoder> matches;

  /// The navigator key for this shell's navigator.
  final GlobalKey<NavigatorState> navigatorKey;
}

/// Helper class to manage shell route state.
class ShellRouteState {
  ShellRouteState({
    required this.shellRoute,
    GlobalKey<NavigatorState>? navigatorKey,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>();

  final ShellRouteBase shellRoute;
  final GlobalKey<NavigatorState> navigatorKey;
  
  /// The current route decoders in this shell's navigation stack.
  final List<RouteDecoder> _stack = [];

  List<RouteDecoder> get stack => List.unmodifiable(_stack);

  void push(RouteDecoder decoder) {
    _stack.add(decoder);
  }

  RouteDecoder? pop() {
    if (_stack.isEmpty) return null;
    return _stack.removeLast();
  }

  void clear() {
    _stack.clear();
  }

  bool get canPop => _stack.length > 1;
}
