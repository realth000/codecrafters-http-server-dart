import 'package:my_http_server/src/constants.dart';
import 'package:my_http_server/src/status_code.dart';

/// Http response instance class.
final class MyHttpResponse {
  /// Constructor.
  const MyHttpResponse({required this.status});

  /// The status code of response.
  final MyHttpStatus status;

  @override
  String toString() {
    final sb = StringBuffer()

      /* Status line */
      ..write(Keys.httpVersion)
      ..write(' ')
      ..write(status.toString())
      ..write(Keys.lineBreak)

      /* Headers */
      ..write(Keys.lineBreak);

    /* Body */

    return sb.toString();
  }
}
