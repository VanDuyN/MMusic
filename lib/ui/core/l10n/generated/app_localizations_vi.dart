// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get errorUnknown => 'Đã xảy ra lỗi, vui lòng thử lại.';

  @override
  String get errorNetwork =>
      'Không kết nối được máy chủ. Vui lòng kiểm tra mạng.';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu, vui lòng thử lại.';

  @override
  String get errorUnauthorized => 'Vui lòng đăng nhập lại.';

  @override
  String get errorNotFound => 'Không tìm thấy nội dung này.';

  @override
  String get errorConflict => 'Dữ liệu đã tồn tại.';

  @override
  String get errorRateLimited =>
      'Bạn thao tác quá nhiều lần, vui lòng thử lại sau ít phút.';

  @override
  String get errorRejected => 'Thông tin gửi đi không hợp lệ.';

  @override
  String get errorServer => 'Máy chủ đang gặp sự cố, vui lòng thử lại sau.';

  @override
  String get startupMisconfigured => 'Ứng dụng chưa được cấu hình đúng';

  @override
  String get startupFailed => 'Không khởi động được ứng dụng';

  @override
  String get startupFailedHint => 'Hãy đóng hẳn ứng dụng rồi mở lại.';

  @override
  String get playbackFailed => 'Không phát được bài hát này.';

  @override
  String get sessionExpired => 'Phiên đăng nhập đã hết hạn.';

  @override
  String get retry => 'Thử lại';

  @override
  String get back => 'Quay lại';

  @override
  String get cancel => 'Huỷ';

  @override
  String get loading => 'Đang tải';

  @override
  String get delete => 'Xoá';

  @override
  String get noData => 'Chưa có dữ liệu';

  @override
  String get noAlbums => 'Chưa có album nào';

  @override
  String get noCategories => 'Chưa có thể loại nào';

  @override
  String get noSongs => 'Chưa có bài hát nào';

  @override
  String get noArtists => 'Chưa có nghệ sĩ nào';

  @override
  String get songs => 'Bài hát';

  @override
  String get artists => 'Nghệ sĩ';

  @override
  String get categories => 'Thể loại';

  @override
  String get play => 'Phát';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get previousSong => 'Bài trước';

  @override
  String get restartSong => 'Phát lại từ đầu';

  @override
  String get nextSong => 'Bài tiếp theo';

  @override
  String get shuffleOn => 'Phát ngẫu nhiên: bật';

  @override
  String get shuffleOff => 'Phát ngẫu nhiên: tắt';

  @override
  String get repeatOff => 'Lặp lại: tắt';

  @override
  String get repeatOne => 'Lặp lại: một bài';

  @override
  String get repeatAll => 'Lặp lại: tất cả';

  @override
  String get lyrics => 'Lời';

  @override
  String get instrumental => 'Đoạn không lời';

  @override
  String get noLyrics => 'Bài hát này chưa có lời';

  @override
  String get nothingPlaying => 'Chưa có bài hát nào đang phát';

  @override
  String get favourite => 'Yêu thích';

  @override
  String get unfavourite => 'Bỏ yêu thích';

  @override
  String get favouriteNeedsLogin => 'Đăng nhập để lưu bài hát yêu thích.';

  @override
  String get favouriteSongs => 'Bài hát yêu thích';

  @override
  String get favouritesNeedLogin => 'Đăng nhập để xem bài hát yêu thích';

  @override
  String get noFavourites => 'Không có bài hát yêu thích nào';

  @override
  String get settings => 'Cài đặt';

  @override
  String get clearHistory => 'Xoá lịch sử nghe';

  @override
  String get clearHistoryQuestion => 'Xoá lịch sử nghe?';

  @override
  String get clearHistoryBody => 'Danh sách nghe gần đây sẽ trống.';

  @override
  String get clearHistoryEverywhereBody =>
      'Danh sách nghe gần đây sẽ trống trên mọi máy dùng tài khoản này.';

  @override
  String get historyCleared => 'Đã xoá lịch sử nghe';

  @override
  String get openSourceLicences => 'Giấy phép mã nguồn mở';

  @override
  String get welcomeBack => 'Chào mừng quay trở lại';

  @override
  String get guestGreeting => 'Bạn muốn nghe gì hôm nay?';

  @override
  String get notifications => 'Thông báo';

  @override
  String get noNotifications => 'Chưa có thông báo nào';

  @override
  String get openMenu => 'Mở menu';

  @override
  String get topAlbums => 'Album nghe nhiều';

  @override
  String get suggestedCategories => 'Thể loại đề xuất';

  @override
  String get forYou => 'Dành cho bạn';

  @override
  String get profile => 'Thông tin cá nhân';

  @override
  String get notLoggedIn => 'Bạn chưa đăng nhập';

  @override
  String get logIn => 'Đăng nhập';

  @override
  String get logOut => 'Đăng xuất';

  @override
  String get logOutQuestion => 'Đăng xuất?';

  @override
  String get logOutBody =>
      'Bạn cần đăng nhập lại để xem bài hát yêu thích và danh sách phát của mình.';

  @override
  String get register => 'Đăng ký';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mật khẩu';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get rememberMe => 'Ghi nhớ đăng nhập';

  @override
  String get noAccountQuestion => 'Bạn chưa có tài khoản?';

  @override
  String get registerNow => 'Đăng ký ngay';

  @override
  String get haveAccountQuestion => 'Bạn đã có tài khoản?';

  @override
  String get logInNow => 'Đăng nhập ngay';

  @override
  String get wrongCredentials => 'Email hoặc mật khẩu không đúng.';

  @override
  String get emailTaken => 'Email này đã được đăng ký.';

  @override
  String get accountCreated => 'Đã tạo tài khoản. Vui lòng đăng nhập.';

  @override
  String get showPassword => 'Hiện mật khẩu';

  @override
  String get hidePassword => 'Ẩn mật khẩu';

  @override
  String get nameRequired => 'Vui lòng nhập họ và tên';

  @override
  String get emailRequired => 'Vui lòng nhập email';

  @override
  String get emailInvalid => 'Email không hợp lệ';

  @override
  String get passwordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get confirmationRequired => 'Vui lòng xác nhận mật khẩu';

  @override
  String get confirmationMismatch => 'Mật khẩu xác nhận không khớp';

  @override
  String get home => 'Trang chủ';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get library => 'Thư viện';

  @override
  String get yourLibrary => 'Thư viện của bạn';

  @override
  String get likedSongs => 'Bài hát bạn yêu thích';

  @override
  String get recentlyPlayed => 'Danh sách nghe gần đây';

  @override
  String get noHistory => 'Bài hát bạn nghe sẽ hiện ở đây';

  @override
  String get clearSearch => 'Xoá nội dung tìm kiếm';

  @override
  String get searchHint => 'Nhập tên bài hát hoặc tên ca sĩ';

  @override
  String get noResults => 'Không tìm thấy kết quả nào';

  @override
  String showAll(int count) {
    return 'Xem tất cả ($count)';
  }

  @override
  String passwordTooShort(int count) {
    return 'Mật khẩu cần ít nhất $count ký tự';
  }

  @override
  String songCount(int count) {
    return '$count bài hát';
  }

  @override
  String historySubtitle(int count) {
    return '$count bài hát, chỉ lưu trên máy này';
  }

  @override
  String historySyncedSubtitle(int count) {
    return '$count bài hát, dùng chung trên các máy của bạn';
  }

  @override
  String get album => 'Album';

  @override
  String get albums => 'Album';

  @override
  String get artist => 'Nghệ sĩ';

  @override
  String get category => 'Thể loại';

  @override
  String get save => 'Lưu';

  @override
  String get changeName => 'Đổi tên';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get currentPassword => 'Mật khẩu hiện tại';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get wrongCurrentPassword => 'Mật khẩu hiện tại không đúng.';

  @override
  String get passwordChanged =>
      'Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.';

  @override
  String get songMenu => 'Tùy chọn';

  @override
  String get playNext => 'Phát tiếp theo';

  @override
  String get addToQueue => 'Thêm vào hàng đợi';

  @override
  String get willPlayNext => 'Bài hát sẽ được phát tiếp theo';

  @override
  String get addedToQueue => 'Đã thêm vào hàng đợi';

  @override
  String get queue => 'Hàng đợi';

  @override
  String get removeFromQueue => 'Bỏ khỏi hàng đợi';

  @override
  String get moveInQueue => 'Kéo để đổi thứ tự';

  @override
  String get playlists => 'Danh sách phát';

  @override
  String get playlistsNeedLogin => 'Đăng nhập để dùng danh sách phát';

  @override
  String get noPlaylists => 'Bạn chưa có danh sách phát nào';

  @override
  String get newPlaylist => 'Tạo danh sách phát';

  @override
  String get playlistName => 'Tên danh sách phát';

  @override
  String get playlistNameRequired => 'Vui lòng nhập tên danh sách phát';

  @override
  String get tooManyPlaylists => 'Bạn đã có tối đa số danh sách phát.';

  @override
  String get playlistFull => 'Danh sách phát này đã đầy.';

  @override
  String get addToPlaylist => 'Thêm vào danh sách phát';

  @override
  String addedToPlaylist(String name) {
    return 'Đã thêm vào $name';
  }

  @override
  String get alreadyInPlaylist => 'Đã có trong danh sách này';

  @override
  String get emptyPlaylist => 'Danh sách phát chưa có bài hát nào';

  @override
  String get playlistGone => 'Danh sách phát này không còn nữa';

  @override
  String get removeFromPlaylist => 'Bỏ khỏi danh sách phát';

  @override
  String get renamePlaylist => 'Đổi tên danh sách phát';

  @override
  String get deletePlaylist => 'Xoá danh sách phát';

  @override
  String get deletePlaylistQuestion => 'Xoá danh sách phát?';

  @override
  String deletePlaylistBody(String name) {
    return '\"$name\" sẽ bị xoá. Các bài hát vẫn còn trong ứng dụng.';
  }

  @override
  String get savedCatalogue =>
      'Không kết nối được máy chủ. Đang hiện danh mục đã lưu.';

  @override
  String passwordTooLong(int count) {
    return 'Mật khẩu dài nhất $count ký tự';
  }

  @override
  String get playbackPosition => 'Vị trí phát';

  @override
  String playbackTime(String position, String total) {
    return '$position trên $total';
  }

  @override
  String get sleepTimer => 'Hẹn giờ tắt nhạc';

  @override
  String afterMinutes(int minutes) {
    return 'Sau $minutes phút';
  }

  @override
  String musicStopsAt(String time) {
    return 'Nhạc dừng lúc $time';
  }

  @override
  String get turnOffSleepTimer => 'Bỏ hẹn giờ';

  @override
  String get deleteAccount => 'Xóa tài khoản';

  @override
  String get deleteAccountWarning =>
      'Tài khoản, bài hát yêu thích và danh sách phát của bạn sẽ bị xóa vĩnh viễn, không khôi phục được.';

  @override
  String get accountDeleted => 'Đã xóa tài khoản.';

  @override
  String get wrongPassword => 'Mật khẩu không đúng.';

  @override
  String get song => 'Bài hát';

  @override
  String get shareSong => 'Chia sẻ bài hát';

  @override
  String get sharePlaylist => 'Chia sẻ danh sách phát';

  @override
  String get sharePlaylistHint =>
      'Ai có liên kết đều xem được tên và các bài hát trong danh sách này.';

  @override
  String get sendLink => 'Gửi liên kết';

  @override
  String get stopSharing => 'Ngừng chia sẻ';

  @override
  String get stopSharingHint => 'Liên kết đã gửi sẽ không mở được nữa.';

  @override
  String get sharingStopped => 'Đã ngừng chia sẻ danh sách phát.';

  @override
  String get linkCopied => 'Đã sao chép liên kết.';

  @override
  String get sharedPlaylist => 'Danh sách phát được chia sẻ';

  @override
  String get playlistNotShared => 'Danh sách phát này không còn được chia sẻ';

  @override
  String get nowPlaying => 'Đang phát';

  @override
  String get playAll => 'Phát tất cả';

  @override
  String get undo => 'Hoàn tác';

  @override
  String songRemoved(String title) {
    return 'Đã bỏ “$title”';
  }

  @override
  String get deleteForGood => 'Xoá';

  @override
  String get emptyPlaylistHint =>
      'Mở menu của một bài hát rồi chọn “Thêm vào danh sách phát”.';

  @override
  String get noPlaylistsHint =>
      'Nhấn dấu + ở góc trên để tạo danh sách đầu tiên.';

  @override
  String get noFavouritesHint =>
      'Nhấn vào trái tim khi đang nghe để lưu bài hát.';
}
