/// Pure-Dart browser action abstraction and fake for downloads and page reloads.
library;

/// Platform-neutral boundary for web download, reload, and base-URI queries.
abstract interface class BrowserActions {
  /// Triggers a browser text file download (e.g. `.json` backup).
  void downloadTextFile(String filename, String content);

  /// Reloads the current page so an installed PWA fetches the latest release.
  void reloadPage();

  /// Returns the current base URL without any `#fragment` for building share links.
  Uri shareBaseUri();
}

/// Recorded download entry captured by [InMemoryBrowserActions].
class RecordedDownload {
  const RecordedDownload({required this.filename, required this.content});

  final String filename;
  final String content;
}

/// Pure-Dart fake [BrowserActions] for VM widget tests.
class InMemoryBrowserActions implements BrowserActions {
  InMemoryBrowserActions({Uri? baseUri})
    : _baseUri =
          baseUri ?? Uri.parse('https://gspencergoog.github.io/job_finder/');

  final Uri _baseUri;

  /// All file downloads triggered during the test.
  final List<RecordedDownload> downloads = <RecordedDownload>[];

  /// Number of times [reloadPage] was called.
  int reloadCount = 0;

  @override
  void downloadTextFile(String filename, String content) {
    downloads.add(RecordedDownload(filename: filename, content: content));
  }

  @override
  void reloadPage() {
    reloadCount++;
  }

  @override
  Uri shareBaseUri() => _baseUri.removeFragment();
}
