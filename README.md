# Bài tập lớn Cơ sở dữ liệu – Quản lý siêu thị

Đồ án xây dựng cơ sở dữ liệu SQL Server để quản lý nhập hàng, bán hàng và tồn kho của siêu thị. Nhóm sử dụng dữ liệu hóa đơn của hệ thống để minh họa nội dung Chương 13 về XML.

## Nội dung đồ án

| Phần | Nội dung | Tài liệu |
|---|---|---|
| Phần 1 – Thiết kế cơ sở dữ liệu | Phân tích nghiệp vụ, vẽ ERD, chuyển sang lược đồ quan hệ, chuẩn hóa đến 3NF và cài đặt trên SQL Server. | [Đề bài](./CSDL_BTL.docx) · [Báo cáo phần 1](./Baocao_Phan1_QuanLySieuThi.docx) · [Sơ đồ ERD](./ERD.jpg) · [Lược đồ quan hệ](./LuocDoQuanHe.jpg) |
| Phần 2 – XML | Xuất hóa đơn sang XML, truy vấn bằng XQuery, tách XML về dạng bảng và kiểm tra hóa đơn bằng DTD, XSD. | [Báo cáo Chương 13](./Baocao_Chuong13_XML_QuanLySieuThi.docx) · [Demo SQL](./Demo_XML.sql) · [Chương trình kiểm tra XML](./KiemTra_XML.py) |

## Hướng dẫn chạy demo

### 1. Tạo cơ sở dữ liệu và chạy truy vấn

> **Lưu ý:** `QL_SieuThi.sql` sẽ xóa cơ sở dữ liệu `QLSieuThi` nếu đã tồn tại rồi tạo lại từ đầu. Hãy chạy trên SQL Server dùng cho thực hành.

1. Mở SQL Server Management Studio (SSMS) và kết nối đến SQL Server.
2. Mở [QL_SieuThi.sql](./QL_SieuThi.sql), nhấn **Execute**. Script tạo 9 bảng, nạp dữ liệu mẫu, tạo view tồn kho và trigger, sau đó chạy 17 truy vấn cùng các ca kiểm thử.
3. Trên cùng máy chủ, mở [Demo_XML.sql](./Demo_XML.sql) và nhấn **Execute**. Đối chiếu `SoDongChiTiet` và `TongDoanhThu` ở bước A với bước G để kiểm tra dữ liệu trước và sau khi chuyển đổi sang XML.

### 2. Kiểm tra hóa đơn XML

Mở PowerShell tại thư mục dự án và chạy:

```powershell
py -m pip install lxml
py KiemTra_XML.py
```

Chương trình kiểm tra hai hóa đơn mẫu theo cú pháp XML, DTD, XSD và quy tắc tính tiền. Trong [mẫu sai số lượng](./Mau_HoaDon_SaiSoLuong.xml), số lượng sản phẩm bằng `0`. DTD chấp nhận cấu trúc của tài liệu, còn XSD phát hiện số lượng phải là số nguyên dương.

## Slide trình chiếu

https://canva.link/iqjjkjf6gek3yhb

## Thành viên và phân công

| Thành viên | Công việc phụ trách |
|---|---|
| **Điền Trần Phước Toàn** – Trưởng nhóm | Xác định phụ thuộc hàm, chuẩn hóa đến 3NF, viết truy vấn thống kê. Giới thiệu dữ liệu có cấu trúc và bán cấu trúc, tổng hợp báo cáo và slide. |
| **Hà Minh Triết** | Phân tích nghiệp vụ và **vẽ ERD**. Thiết kế cây XML hóa đơn, xây dựng DTD và XSD để kiểm tra tài liệu mẫu. |
| **Nguyễn Minh Triết** | Cài đặt bảng, ràng buộc, chỉ mục, view tồn kho và trigger trên SQL Server. Minh họa cách lưu hóa đơn bằng kiểu dữ liệu `xml`. |
| **Vương Tiến Tú** | **Chuyển ERD thành lược đồ quan hệ**, xác định khóa chính, khóa ngoại và khóa ghép. Demo xuất hóa đơn sang XML bằng `FOR XML PATH`. |
| **Phan Thái Vinh** | Tạo dữ liệu mẫu, kiểm thử giao dịch bán hàng và đối chiếu tồn kho. Demo tách chi tiết hóa đơn XML thành bảng bằng `nodes()` và `value()`. |
