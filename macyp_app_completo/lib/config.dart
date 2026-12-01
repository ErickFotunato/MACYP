import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// Para testar em celular físico, troque por o IP da sua máquina na rede.
/// Exemplo: const String? ipDaMaquina = 'http://192.168.0.10:3000';
const String? urlManual = null;

String get baseUrl {
  if (urlManual != null) return urlManual!;
  if (kIsWeb) return 'http://localhost:3000';
  // No emulador Android, "localhost" aponta para o próprio emulador.
  if (Platform.isAndroid) return 'http://10.0.2.2:3000';
  return 'http://localhost:3000';
}
