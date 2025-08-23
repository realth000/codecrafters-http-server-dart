import 'dart:async';
import 'dart:io';

import 'package:my_http_server/src/path_pattern.dart';
import 'package:my_http_server/src/request.dart';
import 'package:my_http_server/src/response.dart';
import 'package:my_http_server/src/status_code.dart';

/// Empty response with status code 200.
const emptyResponse = MyHttpResponse(status: HttpStatusOk());

/// Not found response with status code 200.
const notFoundResponse = MyHttpResponse(status: HttpStatusNotFound());

/// Response messaging the close of connection.
final closeConnectionResponse = MyHttpResponse(
  status: const HttpStatusOk(),
  body: ResponseText('', header: {'Connection': 'close'}),
);

/// The response handler for a route.
typedef RouteHandler = FutureOr<MyHttpResponse> Function(MyHttpRequest request);

/// The http server class.
final class MyHttpServer {
  /// Constructor.
  const MyHttpServer({
    required this.addr,
    required this.port,
    required this.handlers,
  });

  /// IP addr.
  final String addr;

  /// Port.
  final int port;

  /// All handlers.
  final Map<PathPattern, RouteHandler> handlers;

  Future<MyHttpResponse> _onRequest(MyHttpRequest req) async {
    // 1. Construct MyHttpRequest.
    // 2. Find the handler.
    // 3. Return the given response.
    print('onRequest: $req');
    for (final entry in handlers.entries) {
      if (req.method == entry.key.method && entry.key.matchRoute(req.path)) {
        return entry.value.call(req);
      }
    }
    return notFoundResponse;
  }

  /// Start listening requests.
  Future<void> start() async {
    final serverSocket = await ServerSocket.bind(addr, port);
    await for (final clientSocket in serverSocket) {
      clientSocket.listen((data) async {
        final req = await MyHttpRequest.parse(data);
        if (req.connection == 'close') {
          clientSocket.add(closeConnectionResponse.payload());
          await clientSocket.close();
          return;
        }
        final resp = await _onRequest(req);
        clientSocket.add(resp.payload());
      });
    }
  }
}
