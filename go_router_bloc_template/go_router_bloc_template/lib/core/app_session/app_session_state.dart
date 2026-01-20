import 'package:equatable/equatable.dart';

import '../../features/session/data/models/user_model.dart';

class AppSessionState extends Equatable {
  final bool isInitialized;
  final bool isLoggedIn;
  final UserModel? user;

  const AppSessionState({
    required this.isInitialized,
    required this.isLoggedIn,
    required this.user,
  });

  factory AppSessionState.uninitialized() => const AppSessionState(
        isInitialized: false,
        isLoggedIn: false,
        user: null,
      );

  AppSessionState copyWith({
    bool? isInitialized,
    bool? isLoggedIn,
    UserModel? user,
    bool clearUser = false,
  }) {
    return AppSessionState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: clearUser ? null : (user ?? this.user),
    );
  }

  @override
  List<Object?> get props => [isInitialized, isLoggedIn, user];
}
