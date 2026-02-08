# 🌙 Tarot AI: Hành Trình Tâm Linh Cùng Trí Tuệ Nhân Tạo

**Tarot AI** là một ứng dụng bói bài Tarot hiện đại, kết hợp giữa nghệ thuật bói toán truyền thống và sức mạnh của Trí tuệ nhân tạo (Google Gemini). Ứng dụng mang đến một trải nghiệm nghi thức (ritual) sâu sắc, giúp người dùng tìm thấy lời khuyên và sự dẫn dắt từ vũ trụ một cách tinh tế và cá nhân hóa.

![Tarot AI Banner](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![FastAPI](https://img.shields.io/badge/Backend-FastAPI-green?logo=fastapi)
![Gemini AI](https://img.shields.io/badge/AI-Gemini%20Gemma--3--12b--it-orange)

---

## ✨ Tính Năng Nổi Bật

### 1. Trải Nghiệm Nghi Thức Chuyên Nghiệp (Immersive Ritual)
- **Thiền Định (Breathing)**: Giai đoạn bắt đầu với nhịp thở nhẹ nhàng để người dùng tĩnh tâm.
- **Xáo Bài (Shuffling)**: Hiệu ứng xáo bài tương tác, tạo cảm giác kết nối năng lượng.
- **Trải Bài (Spreading)**: Hoạt ảnh trải bài 7 lá theo hình quạt cổ điển.
- **Chọn Bài Tương Tác**: Người dùng tự tay chọn 3 lá bài (Quá khứ - Hiện tại - Vị lai).

### 2. Cá Nhân Hóa Sâu Sắc
- **Tích Hợp Cung Hoàng Đạo**: Sử dụng ngày sinh để đưa ra những thông điệp chiêm tinh phù hợp.
- **Xưng Hô Thân Mật**: AI nhận diện tên người dùng để tạo ra các lời giải mã mang tính cá nhân cao.
- **Gemma-3-12b-it**: Sử dụng model AI mới nhất của Google để có lời giải sâu sắc, uyên bác và giàu cảm xúc bằng tiếng Việt.

### 3. Giao Diện Huyền Bí (Mystical UI)
- **Glassmorphism & Particle Background**: Hiệu ứng kính mờ và nền tinh vân chuyển động rực rỡ.
- **Hỗ trợ Đa Nền Tảng**: Hoạt động mượt mà trên cả Mobile (Android/iOS) và Web.

### 4. Tính Năng Phụ Trợ
- **Lịch Sử Trải Bài**: Lưu trữ và xem lại các lần xem bói trước đó ngay trên thiết bị.
- **Lá Bài Ngày Mới**: Dự đoán nhanh vận mệnh hàng ngày (Daily Card).
- **Backend Caching**: Hệ thống nhớ đệm thông minh giúp phản hồi siêu tốc và tiết kiệm tài nguyên AI.

---

## 🛠️ Công Nghệ Sử Dụng

### Frontend (Flutter)
- **UI/UX**: Google Fonts (Cinzel, Roboto), Lottie Animations, Particle Effects.
- **State Management**: Provider / Local State.
- **Networking**: `http` package với cấu hình bảo mật production.
- **Storage**: `shared_preferences` cho lịch sử người dùng.

### Backend (Python)
- **Framework**: FastAPI (Asynchronous).
- **AI Integration**: Google Generative AI (Gemini SDK).
- **Metadata**: Hệ thống quản lý dữ liệu 78 lá bài Tarot chuẩn Rider-Waite.
- **Deployment**: Hỗ trợ Docker và các môi trường Cloud (cấu hình sẵn CORS và Static Files).

---

## 🚀 Hướng Dẫn Cài Đặt

### 1. Yêu Cầu Cần Thiết
- Flutter SDK (^3.10.8)
- Python 3.9+
- Gemini API Key (Lấy tại [Google AI Studio](https://aistudio.google.com/))

### 2. Setup Backend
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```
Tạo file `.env` và thêm:
```env
GEMINI_API_KEY=YOUR_API_KEY_HERE
CARD_DATA_PATH=static/tarot-images.json
```
Khởi chạy server:
```bash
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### 3. Setup Frontend
```bash
cd frontend
flutter pub get
# Chỉnh sửa ApiService.baseUrl trong lib/services/api_service.dart trỏ về IP server của bạn
flutter run -d chrome  # Hoặc thiết bị mobile
```

---

## 📂 Cấu Trúc Thư Mục
- `/frontend`: Mã nguồn Flutter.
- `/backend`: Mã nguồn FastAPI và dữ liệu Tarot.
- `/assets`: Chứa hình ảnh thẻ bài và logo thương hiệu.

---

## 🛡️ Giấy Phép & Tác Giả
Dự án được phát triển bởi **Văn Trọng**. 
Vui lòng không sao chép hoặc kinh doanh trái phép bộ dữ liệu và hình ảnh thẻ bài đi kèm.

---
*Chúc bạn tìm thấy ánh sáng dẫn lối qua những lá bài!* 🕯️🃏
