# 📱 Tarot AI - Frontend (Flutter)

Chào mừng bạn đến với mã nguồn giao diện của Tarot AI. Đây là một ứng dụng Flutter được thiết kế theo phong cách huyền bí, mang lại trải nghiệm xem bói bài Tarot chân thực và trực quan.

## ✨ Điểm Nhấn Công Nghệ
- **Thiết kế Mystical**: Sử dụng Glassmorphism, nền hạt (Particles) và hiệu ứng chuyển động mượt mà.
- **Trải nghiệm nghi thức**: Quy trình rút bài gồm 4 bước: Tọa thiền (Breathing) -> Xáo bài (Shuffling) -> Trải bài (Spreading) -> Chọn bài.
- **Đa nền tảng**: Tương thích hoàn toàn với Web, Android và iOS.

## 🛠️ Cấu Trúc Mã Nguồn
- `lib/screens/`: Chứa các màn hình chính (Home, Reading, Result, History).
- `lib/services/`: Quản lý API và lưu trữ lịch sử cục bộ.
- `lib/models/`: Định nghĩa các cấu trúc dữ liệu thẻ bài và kết quả đọc.
- `lib/widgets/`: Các thành phần giao diện dùng chung như `ParticleBackground`.

## 🚀 Cài Đặt
1. Đảm bảo bạn đã cài đặt Flutter SDK.
2. Tại thư mục `frontend/`, chạy lệnh:
   ```bash
   flutter pub get
   ```
3. Cấu hình địa chỉ Backend tại `lib/services/api_service.dart`.
4. Chạy ứng dụng:
   ```bash
   flutter run
   ```

## 📸 Màn Hình Chính
- **Trang chủ**: Nhập tên, ngày sinh và câu hỏi.
- **Phòng rút bài**: Không gian thiền định với hiệu ứng xáo bài 3D.
- **Trang kết quả**: Hiển thị lá bài và lời giải mã chi tiết từ AI.
- **Lịch sử**: Lưu lại tất cả hành trình tâm linh của bạn.

---
*Phát triển bởi Vân Trọng*
