# Login Google

App Flutter de autenticación con **Google Sign-In** y **Firebase Auth**, organizada en capas (presentación, dominio y datos), con **BLoC** para el estado, **go_router** para la navegación y **get_it** para la inyección de dependencias.

## Descripción

La aplicación tiene dos pantallas:

1. **Login** (`GoogleLoginPage`, ruta `/`): un botón para iniciar sesión con la cuenta de Google.
2. **Home** (`HomePage`, ruta `/home`): pantalla simple que se muestra después de un ingreso exitoso.

> **Nota:** para algo tan simple puede parecer mucha estructura, pero la idea es que el código pueda modificarse, reemplazarse en partes o crecer en responsabilidades sin tener que reescribirlo.

## Arquitectura

```
lib/
├── main.dart                         # Inicializa Firebase, registra dependencias y arranca MaterialApp.router
├── router/router.dart                # Rutas de go_router: '/' (login) y '/home'
├── home/home_page.dart
└── login/
    ├── getit_config.dart             # Registro de dependencias con get_it
    ├── domain/
    │   ├── repositories/login_google_repository.dart   # Contrato del repositorio
    │   └── use_cases/login_google_use_case.dart        # Caso de uso signInWithGoogle
    ├── data/
    │   └── services/login_google_repository_impl.dart  # Google Sign-In + FirebaseAuth.signInWithCredential
    └── presentation/
        ├── bloc/                     # GoogleLoginBloc, eventos y estados
        ├── pages/google_login_page.dart
        └── widgets/login_google_button.dart
```

**Flujo de login**

1. `GoogleLoginButton` dispara el evento `SignInWithGoogle`.
2. `GoogleLoginBloc` llama a `LoginGoogleUseCase`, que delega en `LoginGoogleRepository`.
3. `LoginGoogleRepositoryImpl` abre el selector de cuentas de Google, obtiene los tokens y con ellos inicia sesión en Firebase Auth.
4. El BLoC emite `GoogleLoginSuccess` o `GoogleLoginFailure`; la página escucha con `BlocListener`, navega a `/home` con `context.go` o muestra un `SnackBar` con el error.

- **BLoC (`flutter_bloc`)**: separa la lógica de la UI. Estados: `LoginInitial`, `GoogleLoginSuccess`, `GoogleLoginFailure`.
- **go_router**: rutas declarativas definidas en `router/router.dart`.
- **get_it**: `LoginGoogleRepository` se registra como lazy singleton y `LoginGoogleUseCase` como singleton; el BLoC recibe el caso de uso por constructor.
- **Principios**: separación en capas, dependencia de abstracciones (el dominio no conoce Firebase) y responsabilidad única por clase.

## Paquetes utilizados

| Paquete | Uso |
|---|---|
| `firebase_core` | Inicializar Firebase |
| `firebase_auth` | Autenticación de usuarios |
| `google_sign_in` | Selector de cuenta y tokens de Google |
| `flutter_bloc` | Manejo de estado con BLoC |
| `go_router` | Navegación |
| `get_it` | Inyección de dependencias |

## Cómo correrlo

Los archivos de configuración de Firebase **no están en el repositorio** (`lib/firebase_options.dart`, `android/app/google-services.json`, `GoogleService-Info.plist`). Para correr la app tenés que conectarla a tu propio proyecto de Firebase:

1. Requisitos: Flutter SDK (Dart ≥ 3.4.4), [Firebase CLI](https://firebase.google.com/docs/cli) y FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Creá un proyecto en la [consola de Firebase](https://console.firebase.google.com/) y habilitá **Authentication → Sign-in method → Google**.
3. Desde la raíz del proyecto, generá la configuración:
   ```bash
   flutterfire configure
   ```
   Esto crea `lib/firebase_options.dart` y los archivos nativos de cada plataforma (ya están en `.gitignore`).
4. **Android**: Google Sign-In necesita la huella SHA-1 de tu keystore de debug. Obtenela con `cd android && ./gradlew signingReport`, agregala en la consola de Firebase (Configuración del proyecto → tu app Android) y volvé a correr `flutterfire configure`. El `applicationId` actual es `login.app`.
5. Instalá dependencias y corré:
   ```bash
   flutter pub get
   flutter run
   ```
