import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'consent_state.dart';

class ConsentCubit extends Cubit<ConsentState> {
  ConsentCubit() : super(ConsentInitial());

  bool get isConsentGiven {
    if (state is ConsentDetermined) {
      return (state as ConsentDetermined).isConsentGiven;
    }
    return false;
  }

  Future<void> initializeConsent() async {
    emit(ConsentLoading());
    final completer = Completer<void>();

    final params = ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        final status = await ConsentInformation.instance.getConsentStatus();
        final inEeaOrUk = await ConsentInformation.instance.isConsentFormAvailable();

        emit(
          ConsentDetermined(
            isConsentGiven: status == ConsentStatus.obtained,
            isConsentRequired: status == ConsentStatus.required,
            isRequestLocationInEeaOrUk: inEeaOrUk,
          ),
        );

        if (!completer.isCompleted) completer.complete();
      },
      (FormError error) {
        if (!completer.isCompleted) completer.complete();
      },
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    });

    return completer.future;
  }

  Future<void> showConsentFlow() async {
    final completer = Completer<void>();

    ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) async {
      final status = await ConsentInformation.instance.getConsentStatus();
      final inEeaOrUk = await ConsentInformation.instance.isConsentFormAvailable();

      emit(
        ConsentDetermined(
          isConsentGiven: status == ConsentStatus.obtained,
          isConsentRequired: status == ConsentStatus.required,
          isRequestLocationInEeaOrUk: inEeaOrUk,
        ),
      );

      completer.complete();
    });

    return completer.future;
  }

  Future<void> showPrivacyOptions() async {
    final completer = Completer<void>();

    ConsentForm.showPrivacyOptionsForm((FormError? error) async {
      final status = await ConsentInformation.instance.getConsentStatus();

      // Keep existing EEA value if possible
      bool inEeaOrUk = false;
      bool isRequired = false;
      if (state is ConsentDetermined) {
        inEeaOrUk = (state as ConsentDetermined).isRequestLocationInEeaOrUk;
        isRequired = (state as ConsentDetermined).isConsentRequired;
      }

      emit(ConsentDetermined(isConsentGiven: status == ConsentStatus.obtained, isConsentRequired: isRequired, isRequestLocationInEeaOrUk: inEeaOrUk));

      completer.complete();
    });

    return completer.future;
  }
}
