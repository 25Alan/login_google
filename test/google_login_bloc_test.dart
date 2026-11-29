import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_pc/login/domain/repositories/login_google_repository.dart';
import 'package:test_pc/login/domain/use_cases/login_google_use_case.dart';
import 'package:test_pc/login/presentation/bloc/google_login_bloc.dart';

class _FailingRepository implements LoginGoogleRepository {
  @override
  Future<UserCredential> signInWithGoogle() async =>
      throw Exception('Failed to sign in with Google: Google sign-in failed');
}

void main() {
  test('emite GoogleLoginFailure cuando el repositorio lanza una Exception',
      () async {
    final bloc = GoogleLoginBloc(
        LoginGoogleUseCase(loginGoogleRepository: _FailingRepository()));

    final future = expectLater(
      bloc.stream,
      emits(isA<GoogleLoginFailure>().having((s) => s.errorMessage,
          'errorMessage', 'No se pudo realizar el ingreso')),
    );
    bloc.add(SignInWithGoogle());
    await future;
    await bloc.close();
  });
}
