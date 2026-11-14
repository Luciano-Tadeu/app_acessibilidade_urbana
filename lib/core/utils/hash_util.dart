import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class HashUtil {
  /// SHA-256 em hexadecimal (64 caracteres).
  ///
  /// Usado para transformar o `device_id` nativo em um identificador anônimo.
  static String sha256Hex(String input, {String salt = ''}) {
    return sha256.convert(utf8.encode('$salt$input')).toString();
  }
}
