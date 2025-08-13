import 'dart:io';

import 'package:my_http_server/http_server.dart';

void main() async {
  final serverSocket = await ServerSocket.bind('0.0.0.0', 4221);
  await for (final clientSocket in serverSocket) {
    clientSocket.write(emptyResponse);
    await clientSocket.close();
  }
}
