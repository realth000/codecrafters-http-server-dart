import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:my_http_server/src/constants.dart';
import 'package:my_http_server/src/request.dart';
import 'package:my_http_server/src/status_code.dart';

/// All types of supported content types in response.
sealed class ResponseBody {
  /// Constructor.
  const ResponseBody({required this.contentType, required this.encoding, this.header = const {}});

  /// The Content-Type field in response.
  final String contentType;

  /// Body data.
  Uint8List get body;

  /// Encoding when response.
  final AcceptEncoding? encoding;

  /// Optional headers.
  final Map<String, String> header;

  /// Get the body after encoded by `encoding`.
  Uint8List get encodedBody => switch (encoding) {
        AcceptEncoding.gzip => Uint8List.fromList(GZipCodec().encode(body)),
        null => body,
      };
}

/// Plain text.
final class ResponseText extends ResponseBody {
  // Not const at all.
  // ignore: prefer_const_constructor_declarations
  /// Constructor.
  ResponseText(String text, {super.encoding, super.header}) : super(contentType: 'text/plain') {
    data = utf8.encode(text);
  }

  /// Body.
  late final Uint8List data;

  @override
  Uint8List get body => data;
}

/// Bytes, or call it octect-stream.
final class ResponseBytes extends ResponseBody {
  /// Constructor.
  const ResponseBytes(this.data, {super.encoding, super.header}) : super(contentType: 'application/octet-stream');

  /// Body, in bytes.
  final Uint8List data;

  @override
  Uint8List get body => data;
}

/// Http response instance class.
final class MyHttpResponse {
  /// Constructor.
  const MyHttpResponse({required this.status, this.body});

  /// The status code of response.
  final MyHttpStatus status;

  /// The body in response.
  final ResponseBody? body;

  /// Get the payload data.
  Uint8List payload() {
    const enc = Utf8Encoder();
    final data = <int>[
      /* Status line */
      ...enc.convert('${Keys.httpVersion} '
          '$status'
          '${Keys.lineBreak}'),
    ];

    final payload = body?.encodedBody ?? body?.body;

    /* Headers */
    if (body != null) {
      data.addAll(enc.convert('Content-Type: ${body!.contentType}${Keys.lineBreak}'));
      if (payload != null) {
        data.addAll(
          enc.convert('Content-Length: ${payload.length} ${Keys.lineBreak}'),
        );
      }

      for (final entry in body!.header.entries) {
        data.addAll(enc.convert('${entry.key}: ${entry.value} ${Keys.lineBreak}'));
      }

      if (body?.encoding != null) {
        data.addAll(enc.convert('Content-Encoding: ${body?.encoding!.value}${Keys.lineBreak}'));
      }
    }
    data.addAll(enc.convert(Keys.lineBreak));

    /* Body */
    if (body != null && body!.body.isNotEmpty) {
      data.addAll(body!.encodedBody);
    }

    return Uint8List.fromList(data);
  }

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
        ..write('Content-Length: ${body!.body.length}')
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
