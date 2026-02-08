# ⚙️ Tarot AI - Backend (FastAPI)

Mã nguồn phía máy chủ của Tarot AI, chịu trách nhiệm xử lý logic thẻ bài và kết nối với Trí tuệ nhân tạo Google Gemini để tạo ra các lời giải mã sâu sắc.

## 🧠 Sức Mạnh AI
Sử dụng model **Gemma-3-12b-it** của Google thông qua Gemini API. AI được huấn luyện (prompting) để đóng vai một bậc thầy Tarot thông thái, phản hồi bằng tiếng Việt với ngôn từ tinh tế và cá nhân hóa dựa trên:
- Tên người dùng.
- Ngày sinh (để tính toán Cung Hoàng Đạo).
- 3 lá bài đã rút (Quá khứ - Hiện tại - Vị lai).

## 🛠️ Tính Năng Kỹ Thuật
- **FastAPI**: Xử lý yêu cầu bất đồng bộ (Async) hiệu quả cao.
- **Tarot Engine**: Một bộ máy xử lý 78 lá bài chuẩn Raider-Waite, hỗ trợ xáo bài và rút bài ngẫu nhiên.
- **Caching**: Hệ thống lưu trữ đệm giúp giảm thiểu số lượng API call đến Gemini, tiết kiệm chi phí và tăng tốc độ phản hồi.
- **CORS Support**: Cấu hình sẵn để kết nối an toàn với ứng dụng Web và Mobile.

## 🚀 Cài Đặt
1. Tạo môi trường ảo: `python -m venv venv`.
2. Cài đặt thư viện: `pip install -r requirements.txt`.
3. Cấu hình file `.env` với các tham số:
   ```env
   GEMINI_API_KEY=your_key
   CARD_DATA_PATH=static/tarot-images.json
   ```
4. Khởi chạy server:
   ```bash
   uvicorn main:app --reload
   ```

## 📡 API Endpoints
- `POST /read`: Nhận thông tin người dùng và trả về lá bài kèm lời giải mã.
- `/images/`: Phục vụ static images cho các lá bài Tarot.

---
*Phát triển bởi Vân Trọng*
