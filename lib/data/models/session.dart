import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/user_profile.dart';

part 'session.freezed.dart';

/// Who is logged in.
@freezed
abstract class Session with _$Session {
  const factory Session({
    /// Null when logged out. Right after a start the profile may hold only
    /// the email address, until the server has answered.
    UserProfile? user,

    /// The server or the clock ended a session the user did not end, and the
    /// user has not been told yet.
    @Default(false) bool expired,
  }) = _Session;

  const Session._();

  bool get isLoggedIn => user != null;
}
