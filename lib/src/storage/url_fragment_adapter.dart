/// Pure-Dart URL fragment boundary and in-memory fake for `#s=` and `#b=`.
library;

import 'dart:async';

/// Abstracts reading, observing, and stripping the browser URL `#fragment`.
abstract interface class UrlFragmentAdapter {
  /// Returns the initial or current URL hash fragment (including `#`).
  String currentFragment();

  /// Emits new hash fragments when `hashchange` occurs during an active session.
  Stream<String> onFragmentChanged();

  /// Removes the `#fragment` from the URL bar without pushing history entries.
  void clearFragment();
}

/// Pure-Dart [UrlFragmentAdapter] fake for unit and widget tests.
class InMemoryUrlFragmentAdapter implements UrlFragmentAdapter {
  InMemoryUrlFragmentAdapter([String initialFragment = ''])
    : _fragment = initialFragment;

  String _fragment;
  int clearCount = 0;
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  /// Simulates an in-session browser `hashchange` event.
  void emitFragment(String fragment) {
    _fragment = fragment;
    if (!_controller.isClosed) {
      _controller.add(fragment);
    }
  }

  /// Releases the internal stream controller in tests.
  Future<void> dispose() => _controller.close();

  @override
  String currentFragment() => _fragment;

  @override
  Stream<String> onFragmentChanged() => _controller.stream;

  @override
  void clearFragment() {
    _fragment = '';
    clearCount++;
  }
}
