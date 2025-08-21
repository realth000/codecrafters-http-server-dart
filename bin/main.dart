import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:my_http_server/http_server.dart';
import 'package:my_http_server/src/http_server.dart';
import 'package:my_http_server/src/request.dart';
import 'package:my_http_server/src/response.dart';

Future<int> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption('directory', abbr: 'd', help: 'specify the directory to provide files for route "/files/*"');

  final cli = parser.parse(args);

  final filesDirectory = cli.option('directory');
  print('filesDirectory: "$filesDirectory"');

  FutureOr<MyHttpResponse> onGetFile(MyHttpRequest request) async {
    final filePath = request.path.split('/files/').last;
    final file = File('$filesDirectory/$filePath');
    return file.existsSync()
        ? MyHttpResponse(status: const HttpStatusOk(), body: ResponseBytes(await file.readAsBytes()))
        : notFoundResponse;
  }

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
      PathRegex(RegExp('/files/.+')): onGetFile,
    },
  );
  await server.start();

  return 0;
}
