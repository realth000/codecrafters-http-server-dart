import 'dart:convert';
import 'dart:typed_data';

import 'package:my_http_server/src/constants.dart';
import 'package:my_http_server/src/request.dart';
import 'package:my_http_server/src/status_code.dart';

/// All types of supported content types in response.
sealed class ResponseBody {
  /// Constructor.
  const ResponseBody({required this.contentType, required this.encoding});

  /// The Content-Type field in response.
  final String contentType;

  /// The Content-Length field in response.
  int get contentLength;

  /// Body data.
  Uint8List get body;

  /// Encoding when response.
  final AcceptEncoding? encoding;
}

/// Plain text.
final class ResponseText extends ResponseBody {
  // Not const at all.
  // ignore: prefer_const_constructor_declarations
  /// Constructor.
  ResponseText(String text, {super.encoding}) : super(contentType: 'text/plain') {
    data = utf8.encode(text);
  }

  /// Body.
  late final Uint8List data;

  @override
  Uint8List get body => data;

  @override
  int get contentLength => data.length;
}

/// Bytes, or call it octect-stream.
final class ResponseBytes extends ResponseBody {
  /// Constructor.
  const ResponseBytes(this.data, {super.encoding}) : super(contentType: 'application/octet-stream');

  /// Body, in bytes.
  final Uint8List data;

  @override
  Uint8List get body => data;

  @override
  int get contentLength => data.length;
}

/// Http response instance class.
final class MyHttpResponse {
  /// Constructor.
  const MyHttpResponse({required this.status, this.body});

  /// The status code of response.
  final MyHttpStatus status;

  /// The body in response.
  final ResponseBody? body;

  @override
  String toString() {
    final sb = StringBuffer()

      /* Status line */
      ..write(Keys.httpVersion)
      ..write(' ')
      ..write(status.toString())
      ..write(Keys.lineBreak);

    /* Headers */
    if (body != null) {
      sb
        ..write('Content-Type: ${body!.contentType}')
        ..write(Keys.lineBreak)
        ..write('Content-Length: ${body!.contentLength}')
        ..write(Keys.lineBreak);

      if (body?.encoding != null) {
        sb
          ..write('Content-Encoding: ${body?.encoding!.value}')
          ..write(Keys.lineBreak);
      }
    }
    sb.write(Keys.lineBreak);

    /* Body */
    if (body != null) {
      for (final code in body!.body) {
        sb.writeCharCode(code);
      }
    }

    return sb.toString();
  }
}
