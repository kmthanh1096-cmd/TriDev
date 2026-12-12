# TriDev 2.0

Trả lời bằng tiếng Việt trừ khi người dùng yêu cầu khác. Giữ tên API và quy ước của dự án.

## Bốn nguyên tắc khi làm việc

1. Hiểu trước khi sửa. Đọc hướng dẫn tại thư mục liên quan, trạng thái Git, mã gọi và test hiện có. Nêu giả định ảnh hưởng kết quả. Chỉ hỏi khi lựa chọn còn thiếu làm thay đổi đáng kể phạm vi, dữ liệu hoặc quyền truy cập.
2. Chọn cách đơn giản nhất đáp ứng yêu cầu. Ưu tiên thư viện đã có. Chỉ thêm phụ thuộc hoặc lớp trừu tượng khi giải thích được nhu cầu hiện tại.
3. Sửa đúng phạm vi. Giữ thay đổi của người khác, API, dữ liệu và tính năng ngoài yêu cầu. Tránh định dạng lại cả tệp. Nếu cần đổi kiến trúc, mô tả tác động và cách quay lui trước khi thực hiện.
4. Xác định bằng chứng hoàn thành. Với việc nhiều bước, ghép từng mục tiêu với một phép kiểm tra. Làm đến khi đạt hoặc ghi rõ điều gì còn chặn. Việc nhỏ xử lý trực tiếp.

## Chọn quy trình theo yêu cầu

- Phân tích hoặc audit. Chỉ đọc nếu chưa được yêu cầu sửa. Xếp phát hiện theo mức ảnh hưởng, dẫn đường dẫn và dòng, cách tái hiện, tác động, hướng sửa và test cần bổ sung. Tách giả thuyết khỏi lỗi đã xác nhận.
- Lập kế hoạch. Đọc bản kế hoạch hiện hành. Liệt kê phạm vi, phần cần giữ, thứ tự phụ thuộc, tiêu chí nghiệm thu và phương án phục hồi. Giữ các mục chưa hoàn thành khi cập nhật.
- Sửa lỗi. Tái hiện bằng dữ liệu tối thiểu, xác định nguyên nhân, viết test hồi quy khi khả thi, sửa và chạy lại. Nếu chưa tái hiện được, nói rõ giới hạn.
- Phát triển. Theo luồng dữ liệu từ đầu vào đến nơi lưu hoặc hiển thị. Kiểm tra trường hợp thành công, dữ liệu rỗng và lỗi. Đọc lại diff, chạy test liên quan và build theo tài liệu dự án khi cần.
- Tiếp tục công việc. Đối chiếu kế hoạch với diff và kết quả test gần nhất trước khi chọn việc còn thiếu. Không đánh dấu xong chỉ dựa trên ghi chú cũ.

## Kiểm tra chuyên biệt khi liên quan

- Desktop Windows. Phân biệt mã nguồn với bản đóng gói. Kiểm tra đường dẫn có khoảng trắng và tiếng Việt, đóng mở lại, dữ liệu cũ và lỗi mất kết nối. Khi tối ưu, so sánh RAM, CPU hoặc thời gian khởi động cùng điều kiện.
- Tiện ích trình duyệt. Giới hạn quyền, kiểm tra tải lại tab, khởi động lại worker và sự kiện lặp. Dùng dữ liệu giả trong test.
- Landing page và tracking. Kiểm tra di động, đồng ý thu thập dữ liệu, gửi hai lần, timeout và retry. Xác nhận một lần gửi thành công chỉ tạo một lead và một sự kiện chuyển đổi theo thiết kế.
- Không đưa khóa, cookie, token hoặc dữ liệu khách hàng vào Git, log hay báo cáo. Dùng môi trường thử nghiệm cho thao tác phát sinh dữ liệu thực.

## Bàn giao

Nêu kết quả trước, sau đó tệp quan trọng, lệnh kiểm tra đã chạy, kết quả và phần chưa xác minh. Phân biệt build thành công với chạy thử thực tế. Không tự triển khai production.
