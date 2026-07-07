import 'package:flutter/material.dart';

/// NewsAPI's free "Developer" plan only allows fetching articles from
/// within the last month. A hardcoded `from=2026-04-02` worked the day
/// it was written but silently starts failing once that date is more
/// than ~30 days in the past. This computes a safe rolling date instead
/// (25 days back, leaving a small margin).
String recentFromDate() {
  final date = DateTime.now().subtract(const Duration(days: 25));
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return "$y-$m-$d";
}

/// Truncates [text] to [maxLength] characters, adding "...." if it was cut.
/// The original code did:
///   text.length > 50 ? text.substring(0, 55) : text
/// which throws a RangeError for any string between 51-54 characters long
/// (asking for index 55 on a 51-char string). This version can never
/// go out of range.
String safeTruncate(String text, {int maxLength = 50}) {
  if (text.length <= maxLength) return text;
  return "${text.substring(0, maxLength)}....";
}

/// Shared news thumbnail widget. Handles three broken-in-the-original cases:
/// 1. urlToImage is null/empty (very common from NewsAPI) -> falls back
///    to a placeholder instead of calling Image.network("").
/// 2. The image URL is non-null but fails to load (dead link, 404, etc.)
///    -> errorBuilder shows a placeholder instead of a red error box.
/// 3. Slow networks -> loadingBuilder shows a spinner instead of a blank
///    gap while the image downloads.
class NewsImage extends StatelessWidget {
  final String url;
  final double height;

  const NewsImage({Key? key, required this.url, this.height = 200})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return _placeholder();
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      height: height,
      width: double.infinity,
      errorBuilder: (context, error, stackTrace) => _placeholder(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: height,
          width: double.infinity,
          color: Colors.grey[900],
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _placeholder() {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[850],
      child: const Center(
        child: Icon(Icons.image_not_supported, color: Colors.white54, size: 40),
      ),
    );
  }
}

/// Shown when a fetch succeeded but the article list is empty, or when a
/// fetch failed outright. Both cases used to render as a silent blank
/// screen with no feedback to the user.
class EmptyOrErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const EmptyOrErrorState({
    Key? key,
    required this.message,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, color: Colors.white54, size: 48),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}