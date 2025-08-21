import 'package:my_http_server/http_server.dart';

void main() async {
  final server = MyHttpServer(
    addr: '0.0.0.0',
    port: 4221,
    handlers: {'/': (_) => emptyResponse},
  );
  await server.start();
}
