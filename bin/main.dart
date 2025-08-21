import 'package:my_http_server/http_server.dart';
import 'package:my_http_server/src/response.dart';

void main() async {
  final server = MyHttpServer(
    addr: '0.0.0.0',
    port: 4221,
    handlers: {
      const PathText('/'): (_) {
        print('[cli]: match "/" ');
        return emptyResponse;
      },
      PathRegex(RegExp('/echo/.+')): (req) {
        print('[cli]: match "/echo"');
        return MyHttpResponse(status: const HttpStatusOk(), body: ResponseText(req.path.split('/').last));
      },
      const PathText('/user-agent'): (req) =>
          MyHttpResponse(status: const HttpStatusOk(), body: ResponseText(req.userAgent)),
    },
  );
  await server.start();
}
