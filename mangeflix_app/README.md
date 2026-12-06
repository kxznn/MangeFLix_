# MangeFlix — App Mobile (Flutter)

```powershell
flutter create --org br.senai mangeflix_app
cd mangeflix_app
Remove-Item test\widget_test.dart
flutter pub get
```
## Como executar

```powershell
flutter doctor
flutter run
```

Por padrão o app usa a API publicada no Railway (`lib/config.dart`). Para usar o backend local:

```powershell
# Emulador Android
flutter run --dart-define=API_URL=http://10.0.2.2:8000

# Celular físico (mesma rede Wi-Fi do PC): troque pelo IP do seu computador
flutter run --dart-define=API_URL=http://192.168.0.10:8000
```

Com `http://` (sem HTTPS) o Android bloqueia o tráfego. Só para testes locais, adicione
`android:usesCleartextTraffic="true"` na tag `<application` do AndroidManifest.xml.

> A API publicada precisa estar com o backend atualizado deste pacote (rotas `/api/token/` e
> `/api/usuarios/cadastro/` e campos `duracao`/`nota`). Faça o commit e o push do backend para o Railway.

## Testes

```powershell
flutter test
flutter analyze
```

## Estrutura
```
lib/
  main.dart            tema, injeção das dependências e troca Login <-> Home
  config.dart          URL da API
  theme.dart           cores e tema escuro
  models/              Filme, Favorito, Usuario
  services/            ApiClient (HTTP + JWT), AuthService, FilmeService, FavoritosStore
  screens/             telas
  widgets/             componentes reutilizáveis
  utils/               funções auxiliares
test/                  testes de modelos e do cliente HTTP
```
