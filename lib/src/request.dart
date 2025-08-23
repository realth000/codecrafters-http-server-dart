import 'dart:async';
import 'dart:typed_data';

import 'package:my_http_server/src/constants.dart';

extension _IterateRequest on Iterator<int> {
  Stream<int> takeWhile(bool Function(int ele) pred) async* {
    while (moveNext()) {
      if (pred.call(current)) {
        yield current;
      } else {
        break;
      }
    }
  }

  /// Read from the stream till next ' ' character then returns all data
  /// have read.
  Future<String> readTillSpace() async => readWhile((e) => e != CodeUnit.space);

  /// Read from the stream till next ' ' character then returns all data
  /// have read.
  Future<String> readTillNewLine() async {
    final s = await readWhilePaired(
      (prev, curr) => prev != CodeUnit.cr || curr != CodeUnit.lf,
    );
    return s;
  }

  /// Read from the stream till `pred` returns false then returns all data
  /// have read.
  ///
  /// In `pred`, `prev` is the last character and `curr` is the current character.
  Future<String> readWhilePaired(
    bool Function(int? prev, int curr) pred,
  ) async {
    int? prev;
    int? lastCh;
    final sb = StringBuffer();
    await for (final x in takeWhile((e) {
      final goNext = pred(prev, e);
      if (goNext) {
        prev = e;
      }
      return goNext;
    })) {
      if (lastCh != null) {
        sb.writeCharCode(lastCh);
      }
      lastCh = x;
    }
    return sb.toString();
  }

  /// Read from the stream till `pred` returns false then returns all data
  /// have read.
  Future<String> readWhile(bool Function(int charCode) pred) async {
    final sb = StringBuffer();
    await for (final x in takeWhile(pred)) {
      sb.writeCharCode(x);
    }
    return sb.toString();
  }
}

/// All supported accept encoding.
enum AcceptEncoding {
  /// Gzip.
  gzip('gzip');

  /// Constructor.
  const AcceptEncoding(this.value);

  /// Encoding name.
  final String value;

  /// Convert String to `AcceptEncoding`.
  static AcceptEncoding? fromString(String s) => switch (s.toLowerCase()) {
        'gzip' => AcceptEncoding.gzip,
        _ => null,
      };
}

/// Http method.
enum Method {
  /// Get
  get,

  /// Post
  post;

  factory Method.fromString(String s) => switch (s.toLowerCase()) {
        'get' => Method.get,
        'post' => Method.post,
        final String v => throw Exception('invalid method $v'),
      };
}

/// The parsed http request.
final class MyHttpRequest {
  const MyHttpRequest._({
    required this.method,
    required this.path,
    required this.httpVersion,
    required this.host,
    required this.userAgent,
    required this.accept,
    required this.acceptEncoding,
    required this.connection,
    required this.body,
  });

  /// Http method.
  final Method method;

  /// Path in the url.
  final String path;

  /// Http version.
  ///
  /// In the challenge, is http 1.1, but we still parse it.
  final String httpVersion;

  /// Specifies server host.
  final String host;

  /// The user agent used by client.
  final String userAgent;

  /// Media types the client can accept
  final String accept;

  /// Encoding requested by client side.
  final List<AcceptEncoding> acceptEncoding;

  /// The connection field in header.
  final String? connection;

  /// The body bytes.
  final Uint8List body;

  /// Parse raw data into http request `MyHttpRequest`.
  static Future<MyHttpRequest> parse(Uint8List data) async {
    final s = data.iterator;

    final method = await s.readTillSpace();
    final path = await s.readTillSpace();
    final httpVersion = await s.readTillNewLine();

    String? userAgent;
    String? accept;
    String? host;
    String? connection;
    final acceptEncoding = <AcceptEncoding>[];
    // Dart iterator sucks. Perhaps use StringScanner is better but I do not
    // want to introduce external dependency.
    // Parse headers.
    while (s.moveNext()) {
      // Till we get '\r\n' where the header ends.
      if (s.current == CodeUnit.cr) {
        break;
      }
      final keySb = StringBuffer();
      await s.takeWhile((e) => e != CodeUnit.colon).forEach(keySb.writeCharCode);
      final key = keySb.toString().trim();
      final value = (await s.readTillNewLine()).trim();

      switch (key.toLowerCase()) {
        case 'ser-agent':
          userAgent = value;
        case 'ccept':
          accept = value;
        case 'ost':
          host = value;
        case 'ccept-encoding':
          for (final encodingStr in value.split(',')) {
            final encoding = AcceptEncoding.fromString(encodingStr.trim());
            if (encoding != null) {
              acceptEncoding.add(encoding);
            }
          }

        case 'onnection':
          connection = value;
      }
    }
    // Pass the lf.
    s.moveNext();

    final body = <int>[];
    while (s.moveNext()) {
      body.add(s.current);
    }

    return MyHttpRequest._(
      method: Method.fromString(method),
      path: path,
      httpVersion: httpVersion,
      host: host ?? '',
      userAgent: userAgent ?? '',
      accept: accept ?? '',
      acceptEncoding: acceptEncoding,
      connection: connection,
      body: Uint8List.fromList(body),
    );
  }

  @override
  String toString() => '''
    Request {
      method: $method
      path: $path
      httpVersion: $httpVersion
      host: $host
      userAgent: $userAgent
      accept: $accept
      acceptEncoding: $acceptEncoding
    }
    ''';
}
