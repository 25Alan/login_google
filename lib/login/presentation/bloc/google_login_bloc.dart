import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_pc/login/domain/use_cases/login_google_use_case.dart';

part 'google_login_event.dart';
part 'google_login_state.dart';

class GoogleLoginBloc extends Bloc<LoginGoogleEvent, GoogleLoginState> {
  final LoginGoogleUseCase _loginGoogleUseCase;

  GoogleLoginBloc(this._loginGoogleUseCase) : super(LoginInitial()) {
    on<SignInWithGoogle>(_onGoToLoginGoogle);
  }

  FutureOr<void> _onGoToLoginGoogle(
      SignInWithGoogle event, Emitter<GoogleLoginState> emit) async {
    try {
      await _loginGoogleUseCase.signInWithGoogle();
      emit(GoogleLoginSuccess());
    } catch (_) {
      // El repositorio envuelve cualquier falla (usuario que cancela, error de
      // red o de Firebase) en una Exception, así que se atrapa todo para que
      // la UI siempre reciba el estado de error.
      emit(GoogleLoginFailure(errorMessage: 'No se pudo realizar el ingreso'));
    }
  }
}
