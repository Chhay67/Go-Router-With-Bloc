import 'package:equatable/equatable.dart';

class AppSessionState extends Equatable {
  final bool isInitialized;
  final bool isLoggedIn;

  const AppSessionState({
    required this.isInitialized,
    required this.isLoggedIn,
  });

  factory AppSessionState.uninitialized() => const AppSessionState(isInitialized: false, isLoggedIn: false);

  AppSessionState copyWith({
    bool? isInitialized,
    bool? isLoggedIn,
  }) {
    return AppSessionState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }

  @override
  List<Object?> get props => [isInitialized, isLoggedIn];
}
