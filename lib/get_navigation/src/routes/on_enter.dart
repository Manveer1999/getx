import 'dart:async';
import 'package:flutter/widgets.dart';
import '../../../route_manager.dart';

/// The result of an [OnEnter] callback.
///
/// Use [Allow] to proceed with navigation or [Block] to prevent it.
/// Both can optionally include a `then` callback for deferred actions.
sealed class OnEnterResult {
  const OnEnterResult();
}

/// Allows navigation to proceed.
///
/// Optionally provide a [then] callback that will be executed after
/// the navigation completes.
class Allow extends OnEnterResult {
  const Allow({this.then});

  /// Optional callback to execute after navigation completes.
  final OnEnterThenCallback? then;
}

/// Blocks navigation from proceeding.
///
/// Use [Block.stop] to simply prevent navigation, or provide a [then]
/// callback to execute alternative actions (like redirecting to another route).
class Block extends OnEnterResult {
  const Block({this.then});

  /// Creates a Block that simply stops navigation without any follow-up action.
  const Block.stop() : then = null;

  /// Optional callback to execute instead of the blocked navigation.
  final OnEnterThenCallback? then;
}

/// Callback type for deferred actions after [OnEnterResult].
typedef OnEnterThenCallback = void Function();

/// The signature for the [OnEnter] callback.
///
/// This callback receives the current route state, the next route state being
/// navigated to, and returns a [FutureOr<OnEnterResult>] which should resolve
/// to [Allow] if navigation is allowed, or [Block] to block navigation.
typedef OnEnter = FutureOr<OnEnterResult> Function(
  BuildContext context,
  RouteDecoder? current,
  RouteDecoder next,
);
