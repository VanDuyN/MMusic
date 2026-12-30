# Lộ trình

Những gì mã nguồn còn thiếu, xếp theo nhóm. Trạng thái: **xong** (kèm nhánh),
**đang làm**, **chưa làm** (kèm lý do hoặc kế hoạch).

## Kiến trúc

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Tài liệu kiến trúc, bảng so sánh | Có luật chung trước khi mã phình ra | xong, `docs/architecture` |
| Lớp dữ liệu tách khỏi widget | JSON và HTTP từng nằm trong widget | xong, `refactor/data-layer` |
| Bỏ hẳn `api`, `view`, `view_model`, `common_widget`, `components`, `services` cũ | Hai cấu trúc song song | xong, `refactor/playback-and-screens` |
| Thư mục `view / view_model / widgets` cho từng tính năng | Biết ngay để mã ở đâu | xong, `refactor/feature-folders` |
| Kiểm thử chặn import sai tầng | Luật không ai kiểm thì sẽ hỏng dần | xong, `chore/strict-lints-and-import-rules` |

## Thư viện nền

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Riverpod thay GetX, Provider | Một cách quản lý trạng thái và cấp phụ thuộc | xong, `refactor/riverpod` |
| go_router | Một bảng đường dẫn, một chỗ chặn chưa đăng nhập | xong, `refactor/go-router` |
| dio có interceptor | Token, 401, thử lại, log ở một chỗ | xong, `refactor/dio-client` |
| freezed + json_serializable | Model bất biến, so sánh được | xong, `refactor/generated-models` |
| cached_network_image | Ảnh bìa không tải lại mỗi lần mở app | xong, `feat/image-cache` |
| Đa ngôn ngữ Việt, Anh (ARB) | Chữ đang viết cứng trong widget | xong, `feat/localisation` |
| Logger, bộ bắt lỗi toàn cục | Lỗi không ai thấy | xong, `feat/logging` |
| Một theme, một bảng màu | Màu viết rải rác thì không đổi được | xong, `refactor/app-theme` |
| Hồ sơ dev, prod | Địa chỉ API phải gõ tay | xong, `feat/build-profiles` |
| Luật lint chặt hơn | Bắt lỗi trước khi chạy | xong, `chore/strict-lints-and-import-rules` |

## Bảo mật

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Token trong Keychain, Keystore | Trước để ở preferences | xong, `fix/secure-token-storage` |
| Bản release bắt buộc https | Token không đi qua mạng dạng chữ thường | xong, `fix/release-requires-https` |
| Gia hạn phiên đăng nhập | Dùng hằng ngày vẫn bị đăng xuất sau 7 ngày | xong, `feat/keep-session`; cả khi quay lại app, `fix/renew-session-on-return` |
| Kiểm kho token trên máy thật | Mới kiểm bằng test | chưa làm, cần thiết bị |
| Quên mật khẩu, xác thực email | Mất mật khẩu là mất tài khoản | chưa làm, cần dịch vụ gửi thư |

## Kiểm thử

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Máy chủ trả dữ liệu méo | Màn hình chỉ xử lý `ApiException`; lỗi loại khác làm màn hình đứng | xong, `test/odd-answers`: mọi lời gọi với 11 kiểu dữ liệu sai, 3 mã trạng thái |
| Test lớp dữ liệu | | xong, `refactor/data-layer` |
| Test trình phát, test màn hình | Giữ các lỗi văng không quay lại | xong, `refactor/playback-and-screens` |
| Test từng view model | | xong, `refactor/riverpod` |
| Test lớp dữ liệu với backend thật | API đổi một bên là bên kia hỏng mà test giả không thấy | xong, `test/against-real-backend` |
| Test tích hợp trên máy ảo | Luồng thật từ đăng nhập tới phát nhạc | chưa làm, cần máy ảo |

## Hiệu năng

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Gửi lại cả hàng đợi, kèm lời, mỗi lần chuyển bài | Hàng đợi dài thành hàng MB qua kênh hệ thống | xong, `perf/queue-updates` |
| Danh sách dựng dần, ảnh giải mã đúng cỡ | Cuộn mượt khi nhiều bài | xong, `refactor/playback-and-screens` |
| Không giật khi có hàng nghìn bài | Mỗi chữ gõ vào ô tìm kiếm lại bỏ dấu mọi tên; đọc, ghi bản lưu JSON chạy trên luồng vẽ | xong, `perf/large-catalogues` |
| Không tải lại danh mục chưa đổi | Mỗi lần mở app tải hơn 1 MB nếu có hàng nghìn bài | xong, `perf/unchanged-catalogue` |
| Tìm bài hát qua máy chủ, từng trang 30 bài | Kết quả dài không phải dựng một lần, và tìm thấy cả bài vừa thêm | xong, `feature/server-search` |
| Tải danh mục theo trang | Cần khi có hàng nghìn bài | chưa làm: app vẫn giữ cả danh mục (chỉ tải lại khi đổi) vì yêu thích, danh sách phát, lịch sử và lúc mất mạng đều dùng tới |

## Trải nghiệm

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Biểu tượng riêng cho thông báo phát nhạc | Biểu tượng app nhiều màu lên thanh trạng thái Android chỉ còn một khối trắng | xong, `fix/notification-icon`; chưa xem trên máy |
| Tải lại danh mục khi quay lại app | App mở cả ngày vẫn hiện danh sách cũ, có mạng lại vẫn phải tự kéo | xong, `feat/refresh-on-return`; cả mục yêu thích, `fix/favourites-on-return` |
| Đổi thứ tự bài trong danh sách phát | Chỉ thêm được vào cuối | xong, `feat/reorder-playlist` |
| Mục "Album nghe nhiều" xếp theo lượt nghe thật | Trước đây chỉ là sáu album đầu danh sách | xong, `feat/play-counts` |
| Trạng thái đang tải, rỗng, lỗi, thử lại | Trước đó màn hình trắng | xong, `refactor/playback-and-screens` |
| Lặp, trộn bài, yêu thích trong trình phát | Nút có mà không chạy | xong, `refactor/playback-and-screens` |
| Thư viện, tìm kiếm dùng dữ liệu thật | Trước là số giả | xong, `refactor/playback-and-screens` |
| Xem hàng đợi, menu của bài hát | | xong, `feat/queue-and-song-menu` |
| Danh sách phát của người dùng | Nút có mà không chạy | xong, `feat/playlists` |
| Nghe tiếp sau khi mở lại app | | xong, `feat/resume-last-queue` |
| Đồng bộ lịch sử nghe giữa các máy | Trước chỉ nằm trên một máy | xong, `feature/history-sync`: chưa đăng nhập hay mất mạng vẫn ghi trên máy |
| Đổi tên, đổi mật khẩu | | xong, `feat/account-settings` |
| Xóa tài khoản | Hai kho ứng dụng bắt buộc | xong, `feat/delete-account` |
| Biểu tượng iPhone vẫn là của Flutter, màn mở app chớp trắng | Nhìn vào là biết app chưa hoàn thiện | xong, `fix/launch-screen-and-icons` |
| Chữ và biểu tượng chìm vào nền đen | Dòng tắt trong Cài đặt, biểu tượng hẹn giờ, viền hộp thoại không nhìn thấy | xong, `fix/dark-theme` |
| Tương phản của nút chính và thanh lời bài hát | Chữ trắng trên màu thương hiệu mới đạt 3,1 và 2,4 trên 1, chuẩn là 4,5 và 3 | xong: nền sau chữ trắng đổi sang `primaryStrong` (5,4 trên 1), có kiểm thử đo |
| Xem danh mục khi mất mạng | | xong, `feat/offline-catalogue` |
| Chữ cỡ lớn và trình đọc màn hình | Người mắt kém không dùng được trang chủ và thanh phát | xong, `fix/large-text-and-screen-readers` |
| Hẹn giờ tắt nhạc | Người nghe trước khi ngủ | xong, `feat/sleep-timer` |
| Tải bài về máy | | chưa làm, cần quyết về bản quyền và dung lượng |
| Thông báo đẩy | | chưa làm, cần dự án Firebase |
| Gợi ý bài hát theo người nghe | Mục "Dành cho bạn" chỉ là 20 bài đầu danh mục | xong, `feature/suggestions`: máy chủ chọn theo lịch sử nghe và yêu thích; khách và lúc mất mạng thấy như cũ |
| Chia sẻ bài hát và danh sách phát bằng liên kết | Không có cách nào gửi cho người khác | xong, `feature/sharing`: gửi liên kết, mở liên kết không cần tài khoản, chủ danh sách ngừng chia sẻ được; tự mở app không cần bấm nút thì phải có tên miền https |
| Lời chạy theo nhạc | Lời chỉ là một khối chữ | xong, `feature/synced-lyrics`: tô dòng đang hát, bấm dòng để tua; bài không có mốc thời gian vẫn hiện lời như cũ |

## Tài liệu

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| Giấy phép của font Roboto | Font đi kèm app theo Apache 2.0, phải kèm bản giấy phép | xong, `fix/font-licence`: có trong repo và trong trang giấy phép của app |
| README, cài đặt, xử lý sự cố | Người mới chạy được trong vài phút | xong, `docs/readme` |
| CHANGELOG | | xong, `docs/readme` |
| Ảnh chụp màn hình | | chưa làm, cần máy ảo |

## Vận hành

| Thiếu gì | Vì sao cần | Trạng thái |
|---|---|---|
| GitHub Actions: định dạng, analyze, test | Lỗi lộ ra trước khi gộp | xong, `ci/analyze-and-test` |
| Bản dựng ký phát hành | | chưa làm, cần khóa ký của chủ |
