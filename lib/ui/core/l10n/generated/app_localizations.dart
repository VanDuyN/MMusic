import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @errorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi, vui lòng thử lại.'**
  String get errorUnknown;

  /// No description provided for @errorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Vui lòng kiểm tra mạng.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ phản hồi quá lâu, vui lòng thử lại.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng đăng nhập lại.'**
  String get errorUnauthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy nội dung này.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu đã tồn tại.'**
  String get errorConflict;

  /// No description provided for @errorRateLimited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác quá nhiều lần, vui lòng thử lại sau ít phút.'**
  String get errorRateLimited;

  /// No description provided for @errorRejected.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin gửi đi không hợp lệ.'**
  String get errorRejected;

  /// No description provided for @errorServer.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ đang gặp sự cố, vui lòng thử lại sau.'**
  String get errorServer;

  /// No description provided for @startupMisconfigured.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chưa được cấu hình đúng'**
  String get startupMisconfigured;

  /// No description provided for @startupFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không khởi động được ứng dụng'**
  String get startupFailed;

  /// No description provided for @startupFailedHint.
  ///
  /// In vi, this message translates to:
  /// **'Hãy đóng hẳn ứng dụng rồi mở lại.'**
  String get startupFailedHint;

  /// No description provided for @playbackFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không phát được bài hát này.'**
  String get playbackFailed;

  /// No description provided for @sessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn.'**
  String get sessionExpired;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get loading;

  /// No description provided for @delete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get delete;

  /// No description provided for @noData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get noData;

  /// No description provided for @noAlbums.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có album nào'**
  String get noAlbums;

  /// No description provided for @noCategories.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thể loại nào'**
  String get noCategories;

  /// No description provided for @noSongs.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài hát nào'**
  String get noSongs;

  /// No description provided for @noArtists.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có nghệ sĩ nào'**
  String get noArtists;

  /// No description provided for @songs.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát'**
  String get songs;

  /// No description provided for @artists.
  ///
  /// In vi, this message translates to:
  /// **'Nghệ sĩ'**
  String get artists;

  /// No description provided for @categories.
  ///
  /// In vi, this message translates to:
  /// **'Thể loại'**
  String get categories;

  /// No description provided for @play.
  ///
  /// In vi, this message translates to:
  /// **'Phát'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get pause;

  /// No description provided for @previousSong.
  ///
  /// In vi, this message translates to:
  /// **'Bài trước'**
  String get previousSong;

  /// No description provided for @restartSong.
  ///
  /// In vi, this message translates to:
  /// **'Phát lại từ đầu'**
  String get restartSong;

  /// No description provided for @nextSong.
  ///
  /// In vi, this message translates to:
  /// **'Bài tiếp theo'**
  String get nextSong;

  /// No description provided for @shuffleOn.
  ///
  /// In vi, this message translates to:
  /// **'Phát ngẫu nhiên: bật'**
  String get shuffleOn;

  /// No description provided for @shuffleOff.
  ///
  /// In vi, this message translates to:
  /// **'Phát ngẫu nhiên: tắt'**
  String get shuffleOff;

  /// No description provided for @repeatOff.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại: tắt'**
  String get repeatOff;

  /// No description provided for @repeatOne.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại: một bài'**
  String get repeatOne;

  /// No description provided for @repeatAll.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại: tất cả'**
  String get repeatAll;

  /// No description provided for @lyrics.
  ///
  /// In vi, this message translates to:
  /// **'Lời'**
  String get lyrics;

  /// No description provided for @instrumental.
  ///
  /// In vi, this message translates to:
  /// **'Đoạn không lời'**
  String get instrumental;

  /// No description provided for @noLyrics.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát này chưa có lời'**
  String get noLyrics;

  /// No description provided for @nothingPlaying.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài hát nào đang phát'**
  String get nothingPlaying;

  /// No description provided for @favourite.
  ///
  /// In vi, this message translates to:
  /// **'Yêu thích'**
  String get favourite;

  /// No description provided for @unfavourite.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ yêu thích'**
  String get unfavourite;

  /// No description provided for @favouriteNeedsLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để lưu bài hát yêu thích.'**
  String get favouriteNeedsLogin;

  /// No description provided for @favouriteSongs.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát yêu thích'**
  String get favouriteSongs;

  /// No description provided for @favouritesNeedLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để xem bài hát yêu thích'**
  String get favouritesNeedLogin;

  /// No description provided for @noFavourites.
  ///
  /// In vi, this message translates to:
  /// **'Không có bài hát yêu thích nào'**
  String get noFavourites;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @clearHistory.
  ///
  /// In vi, this message translates to:
  /// **'Xoá lịch sử nghe'**
  String get clearHistory;

  /// No description provided for @clearHistoryQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá lịch sử nghe?'**
  String get clearHistoryQuestion;

  /// No description provided for @clearHistoryBody.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách nghe gần đây sẽ trống.'**
  String get clearHistoryBody;

  /// No description provided for @clearHistoryEverywhereBody.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách nghe gần đây sẽ trống trên mọi máy dùng tài khoản này.'**
  String get clearHistoryEverywhereBody;

  /// No description provided for @historyCleared.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá lịch sử nghe'**
  String get historyCleared;

  /// No description provided for @openSourceLicences.
  ///
  /// In vi, this message translates to:
  /// **'Giấy phép mã nguồn mở'**
  String get openSourceLicences;

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng quay trở lại'**
  String get welcomeBack;

  /// No description provided for @guestGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn nghe gì hôm nay?'**
  String get guestGreeting;

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get noNotifications;

  /// No description provided for @openMenu.
  ///
  /// In vi, this message translates to:
  /// **'Mở menu'**
  String get openMenu;

  /// No description provided for @topAlbums.
  ///
  /// In vi, this message translates to:
  /// **'Album nghe nhiều'**
  String get topAlbums;

  /// No description provided for @suggestedCategories.
  ///
  /// In vi, this message translates to:
  /// **'Thể loại đề xuất'**
  String get suggestedCategories;

  /// No description provided for @forYou.
  ///
  /// In vi, this message translates to:
  /// **'Dành cho bạn'**
  String get forYou;

  /// No description provided for @profile.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get profile;

  /// No description provided for @notLoggedIn.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa đăng nhập'**
  String get notLoggedIn;

  /// No description provided for @logIn.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get logIn;

  /// No description provided for @logOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logOut;

  /// No description provided for @logOutQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất?'**
  String get logOutQuestion;

  /// No description provided for @logOutBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đăng nhập lại để xem bài hát yêu thích và danh sách phát của mình.'**
  String get logOutBody;

  /// No description provided for @register.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get register;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get confirmPassword;

  /// No description provided for @rememberMe.
  ///
  /// In vi, this message translates to:
  /// **'Ghi nhớ đăng nhập'**
  String get rememberMe;

  /// No description provided for @noAccountQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có tài khoản?'**
  String get noAccountQuestion;

  /// No description provided for @registerNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký ngay'**
  String get registerNow;

  /// No description provided for @haveAccountQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có tài khoản?'**
  String get haveAccountQuestion;

  /// No description provided for @logInNow.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập ngay'**
  String get logInNow;

  /// No description provided for @wrongCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc mật khẩu không đúng.'**
  String get wrongCredentials;

  /// No description provided for @emailTaken.
  ///
  /// In vi, this message translates to:
  /// **'Email này đã được đăng ký.'**
  String get emailTaken;

  /// No description provided for @accountCreated.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo tài khoản. Vui lòng đăng nhập.'**
  String get accountCreated;

  /// No description provided for @showPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get hidePassword;

  /// No description provided for @nameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ và tên'**
  String get nameRequired;

  /// No description provided for @emailRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get passwordRequired;

  /// No description provided for @confirmationRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng xác nhận mật khẩu'**
  String get confirmationRequired;

  /// No description provided for @confirmationMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu xác nhận không khớp'**
  String get confirmationMismatch;

  /// No description provided for @home.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get home;

  /// No description provided for @search.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get search;

  /// No description provided for @library.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện'**
  String get library;

  /// No description provided for @yourLibrary.
  ///
  /// In vi, this message translates to:
  /// **'Thư viện của bạn'**
  String get yourLibrary;

  /// No description provided for @likedSongs.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát bạn yêu thích'**
  String get likedSongs;

  /// No description provided for @recentlyPlayed.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách nghe gần đây'**
  String get recentlyPlayed;

  /// No description provided for @noHistory.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát bạn nghe sẽ hiện ở đây'**
  String get noHistory;

  /// No description provided for @clearSearch.
  ///
  /// In vi, this message translates to:
  /// **'Xoá nội dung tìm kiếm'**
  String get clearSearch;

  /// No description provided for @searchHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên bài hát hoặc tên ca sĩ'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy kết quả nào'**
  String get noResults;

  /// No description provided for @showAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ({count})'**
  String showAll(int count);

  /// No description provided for @passwordTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu cần ít nhất {count} ký tự'**
  String passwordTooShort(int count);

  /// No description provided for @songCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} bài hát'**
  String songCount(int count);

  /// No description provided for @historySubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} bài hát, chỉ lưu trên máy này'**
  String historySubtitle(int count);

  /// No description provided for @historySyncedSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{count} bài hát, dùng chung trên các máy của bạn'**
  String historySyncedSubtitle(int count);

  /// No description provided for @album.
  ///
  /// In vi, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @albums.
  ///
  /// In vi, this message translates to:
  /// **'Album'**
  String get albums;

  /// No description provided for @artist.
  ///
  /// In vi, this message translates to:
  /// **'Nghệ sĩ'**
  String get artist;

  /// No description provided for @category.
  ///
  /// In vi, this message translates to:
  /// **'Thể loại'**
  String get category;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @changeName.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên'**
  String get changeName;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @wrongCurrentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng.'**
  String get wrongCurrentPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.'**
  String get passwordChanged;

  /// No description provided for @songMenu.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn'**
  String get songMenu;

  /// No description provided for @playNext.
  ///
  /// In vi, this message translates to:
  /// **'Phát tiếp theo'**
  String get playNext;

  /// No description provided for @addToQueue.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào hàng đợi'**
  String get addToQueue;

  /// No description provided for @willPlayNext.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát sẽ được phát tiếp theo'**
  String get willPlayNext;

  /// No description provided for @addedToQueue.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào hàng đợi'**
  String get addedToQueue;

  /// No description provided for @queue.
  ///
  /// In vi, this message translates to:
  /// **'Hàng đợi'**
  String get queue;

  /// No description provided for @removeFromQueue.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi hàng đợi'**
  String get removeFromQueue;

  /// No description provided for @moveInQueue.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để đổi thứ tự'**
  String get moveInQueue;

  /// No description provided for @playlists.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát'**
  String get playlists;

  /// No description provided for @playlistsNeedLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập để dùng danh sách phát'**
  String get playlistsNeedLogin;

  /// No description provided for @noPlaylists.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có danh sách phát nào'**
  String get noPlaylists;

  /// No description provided for @newPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Tạo danh sách phát'**
  String get newPlaylist;

  /// No description provided for @playlistName.
  ///
  /// In vi, this message translates to:
  /// **'Tên danh sách phát'**
  String get playlistName;

  /// No description provided for @playlistNameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên danh sách phát'**
  String get playlistNameRequired;

  /// No description provided for @tooManyPlaylists.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã có tối đa số danh sách phát.'**
  String get tooManyPlaylists;

  /// No description provided for @playlistFull.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát này đã đầy.'**
  String get playlistFull;

  /// No description provided for @addToPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào danh sách phát'**
  String get addToPlaylist;

  /// No description provided for @addedToPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm vào {name}'**
  String addedToPlaylist(String name);

  /// No description provided for @alreadyInPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Đã có trong danh sách này'**
  String get alreadyInPlaylist;

  /// No description provided for @emptyPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát chưa có bài hát nào'**
  String get emptyPlaylist;

  /// No description provided for @playlistGone.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát này không còn nữa'**
  String get playlistGone;

  /// No description provided for @removeFromPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ khỏi danh sách phát'**
  String get removeFromPlaylist;

  /// No description provided for @renamePlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tên danh sách phát'**
  String get renamePlaylist;

  /// No description provided for @deletePlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Xoá danh sách phát'**
  String get deletePlaylist;

  /// No description provided for @deletePlaylistQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Xoá danh sách phát?'**
  String get deletePlaylistQuestion;

  /// No description provided for @deletePlaylistBody.
  ///
  /// In vi, this message translates to:
  /// **'\"{name}\" sẽ bị xoá. Các bài hát vẫn còn trong ứng dụng.'**
  String deletePlaylistBody(String name);

  /// No description provided for @savedCatalogue.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Đang hiện danh mục đã lưu.'**
  String get savedCatalogue;

  /// No description provided for @passwordTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu dài nhất {count} ký tự'**
  String passwordTooLong(int count);

  /// No description provided for @playbackPosition.
  ///
  /// In vi, this message translates to:
  /// **'Vị trí phát'**
  String get playbackPosition;

  /// No description provided for @playbackTime.
  ///
  /// In vi, this message translates to:
  /// **'{position} trên {total}'**
  String playbackTime(String position, String total);

  /// No description provided for @sleepTimer.
  ///
  /// In vi, this message translates to:
  /// **'Hẹn giờ tắt nhạc'**
  String get sleepTimer;

  /// No description provided for @afterMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Sau {minutes} phút'**
  String afterMinutes(int minutes);

  /// No description provided for @musicStopsAt.
  ///
  /// In vi, this message translates to:
  /// **'Nhạc dừng lúc {time}'**
  String musicStopsAt(String time);

  /// No description provided for @turnOffSleepTimer.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ hẹn giờ'**
  String get turnOffSleepTimer;

  /// No description provided for @deleteAccount.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài khoản'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản, bài hát yêu thích và danh sách phát của bạn sẽ bị xóa vĩnh viễn, không khôi phục được.'**
  String get deleteAccountWarning;

  /// No description provided for @accountDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa tài khoản.'**
  String get accountDeleted;

  /// No description provided for @wrongPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu không đúng.'**
  String get wrongPassword;

  /// No description provided for @song.
  ///
  /// In vi, this message translates to:
  /// **'Bài hát'**
  String get song;

  /// No description provided for @shareSong.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ bài hát'**
  String get shareSong;

  /// No description provided for @sharePlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ danh sách phát'**
  String get sharePlaylist;

  /// No description provided for @sharePlaylistHint.
  ///
  /// In vi, this message translates to:
  /// **'Ai có liên kết đều xem được tên và các bài hát trong danh sách này.'**
  String get sharePlaylistHint;

  /// No description provided for @sendLink.
  ///
  /// In vi, this message translates to:
  /// **'Gửi liên kết'**
  String get sendLink;

  /// No description provided for @stopSharing.
  ///
  /// In vi, this message translates to:
  /// **'Ngừng chia sẻ'**
  String get stopSharing;

  /// No description provided for @stopSharingHint.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết đã gửi sẽ không mở được nữa.'**
  String get stopSharingHint;

  /// No description provided for @sharingStopped.
  ///
  /// In vi, this message translates to:
  /// **'Đã ngừng chia sẻ danh sách phát.'**
  String get sharingStopped;

  /// No description provided for @linkCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép liên kết.'**
  String get linkCopied;

  /// No description provided for @sharedPlaylist.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát được chia sẻ'**
  String get sharedPlaylist;

  /// No description provided for @playlistNotShared.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách phát này không còn được chia sẻ'**
  String get playlistNotShared;

  /// No description provided for @nowPlaying.
  ///
  /// In vi, this message translates to:
  /// **'Đang phát'**
  String get nowPlaying;

  /// No description provided for @playAll.
  ///
  /// In vi, this message translates to:
  /// **'Phát tất cả'**
  String get playAll;

  /// No description provided for @undo.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get undo;

  /// No description provided for @songRemoved.
  ///
  /// In vi, this message translates to:
  /// **'Đã bỏ “{title}”'**
  String songRemoved(String title);

  /// No description provided for @deleteForGood.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get deleteForGood;

  /// No description provided for @emptyPlaylistHint.
  ///
  /// In vi, this message translates to:
  /// **'Mở menu của một bài hát rồi chọn “Thêm vào danh sách phát”.'**
  String get emptyPlaylistHint;

  /// No description provided for @noPlaylistsHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn dấu + ở góc trên để tạo danh sách đầu tiên.'**
  String get noPlaylistsHint;

  /// No description provided for @noFavouritesHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn vào trái tim khi đang nghe để lưu bài hát.'**
  String get noFavouritesHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
