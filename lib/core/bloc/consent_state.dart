abstract class ConsentState {
  const ConsentState();
}

class ConsentInitial extends ConsentState {}

class ConsentLoading extends ConsentState {}

class ConsentDetermined extends ConsentState {
  final bool isConsentGiven;
  final bool isConsentRequired;
  final bool isRequestLocationInEeaOrUk;

  const ConsentDetermined({required this.isConsentGiven, required this.isConsentRequired, required this.isRequestLocationInEeaOrUk});
}
