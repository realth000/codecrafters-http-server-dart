/// The basic class of all possible http status implemented in this http server.
sealed class MyHttpStatus {
  const MyHttpStatus(this.code, this.text);

  /// Status code.
  final int code;

  /// Status text.
  final String text;

  @override
  String toString() => '$code $text';
}

/// Http status 200, OK
final class HttpStatusOk extends MyHttpStatus {
  /// Constructor.
  const HttpStatusOk() : super(200, 'OK');
}

/// Http status 201, Created
final class HttpStatusCreated extends MyHttpStatus {
  /// Constructor.
  const HttpStatusCreated() : super(201, 'Created');
}

/// Http status 404, Not Found
final class HttpStatusNotFound extends MyHttpStatus {
  /// Constructor.
  const HttpStatusNotFound() : super(404, 'Not Found');
}
