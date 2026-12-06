/// Endereço do backend Django.
///
/// Por padrão aponta para a API publicada no Railway. Para usar o servidor local:
///   Emulador Android: flutter run --dart-define=API_URL=http://10.0.2.2:8000
///   Celular físico:   flutter run --dart-define=API_URL=http://<IP-do-PC>:8000
const String kApiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://mangeflix-production-d61cb39b.up.railway.app',
);
