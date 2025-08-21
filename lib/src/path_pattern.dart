/// All types of route paths.
sealed class PathPattern {
  /// Constructor.
  const PathPattern();

  /// Check if match the route.
  // Implement it.
  // ignore: avoid_unused_parameters
  bool matchRoute(String route);
}

/// Plain text path.
final class PathText extends PathPattern {
  /// Constructor.
  const PathText(this.path);

  /// The route to match.
  final String path;

  @override
  bool matchRoute(String route) => path == route;
}

/// Use regex to match the route.
final class PathRegex extends PathPattern {
  /// Constructor.
  const PathRegex(this.re);

  /// Regex to match the route.
  final RegExp re;

  @override
  bool matchRoute(String route) => re.hasMatch(route);
}
