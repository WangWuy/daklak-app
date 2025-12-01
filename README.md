## Daklak Flutter Scaffold

Skeleton Flutter app aligned với web API (`daklak-fe/src/components/api.js`) kèm sẵn:

- Riverpod cho state (theme, locale, auth).
- GoRouter shell-route cho 5 tab: home, about, categories, gallery, search.
- Dio client có header token + Accept-Language.
- Theme sáng/tối, toggle ngôn ngữ (vi/en) và lưu SharedPreferences.
- Repo stub cho auth, posts, images, videos, user profile.

### Khởi chạy
1. Cài Flutter SDK.
2. Từ thư mục `daklak_flutter`, tạo platform files (nếu cần): `flutter create .`
3. Cài deps: `flutter pub get`
4. Chạy: `flutter run`

### Nối API
- `core/config/env.dart`: baseUrl.
- `data/repositories/*`: map tới endpoint thực (đã khớp với api.js).
- Thêm model & UI cho từng màn trong `presentation/features/*`.
