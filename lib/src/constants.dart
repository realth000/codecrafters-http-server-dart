/// All constants used in this library.
abstract class Keys {
  /// Http version header.
  static const httpVersion = 'HTTP/1.1';

  /// The line break used in http response.
  static const lineBreak = '\r\n';
}

/// All code units used in server.
abstract class CodeUnit {
  /// The code unit of ' '.
  static const space = 32;

  /// The code unit of '\r'.
  static const cr = 13;

  /// The code unit of '\n'.
  static const lf = 10;

  /// The code unit of ':'.
  static const colon = 58;
}
