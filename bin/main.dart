import 'dart:io';

import 'package:my_http_server/src/http_server.dart';

void main() async {
  final serverSocket = await ServerSocket.bind('0.0.0.0', 4221);
  await for (final clientSocket in serverSocket) {
    clientSocket.write('HTTP/1.1 200 OK\r\n\r\n');
    await clientSocket.close();
  }
}
