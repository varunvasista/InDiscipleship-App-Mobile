import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpData {
  final String fullName;
  final String username;
  final String password;
  final String language;
  final String ageGroup;
  final String country;
  final bool acceptedTerms;

  SignUpData({
    required this.fullName,
    required this.username,
    required this.password,
    required this.language,
    required this.ageGroup,
    required this.country,
    required this.acceptedTerms,
  });
}

class SignUpDataNotifier extends Notifier<SignUpData?> {
  @override
  SignUpData? build() => null;

  void set(SignUpData? data) => state = data;
}

final signUpDataProvider =
    NotifierProvider<SignUpDataNotifier, SignUpData?>(SignUpDataNotifier.new);
