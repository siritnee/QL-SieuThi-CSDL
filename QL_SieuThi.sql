/*
  Bo cuc:
    0. Tao database
    1. Tao bang va rang buoc
    2. Tao chi muc cho khoa ngoai
    3. Du lieu mau
    4. View ton kho
    5. Trigger kiem tra nghiep vu
    6. Truy van thong ke (Q1 - Q17)
    7. Kiem thu rang buoc (cac ca bi chan co chu dich)
    8. Demo giao dich ban hang hop le (ROLLBACK, khong doi du lieu mau)
*/

-- 0. TAO DATABASE

USE master;
GO
IF DB_ID(N'QLSieuThi') IS NOT NULL
BEGIN
    ALTER DATABASE QLSieuThi SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLSieuThi;
END;
GO
CREATE DATABASE QLSieuThi;
GO
USE QLSieuThi;
GO

-- 1. TAO BANG VA RANG BUOC

CREATE TABLE dbo.LoaiSanPham (
    MaLoai  VARCHAR(10)   NOT NULL,
    TenLoai NVARCHAR(100) NOT NULL,
    CONSTRAINT PK_LoaiSanPham PRIMARY KEY (MaLoai),
    CONSTRAINT UQ_LoaiSanPham_TenLoai UNIQUE (TenLoai)
);

CREATE TABLE dbo.NhaCungCap (
    MaNCC     VARCHAR(10)   NOT NULL,
    TenNCC    NVARCHAR(150) NOT NULL,
    DienThoai VARCHAR(15)   NOT NULL,
    DiaChi    NVARCHAR(200) NOT NULL,
    CONSTRAINT PK_NhaCungCap PRIMARY KEY (MaNCC),
    CONSTRAINT UQ_NhaCungCap_DienThoai UNIQUE (DienThoai),
    CONSTRAINT CK_NhaCungCap_DienThoai CHECK
        (DienThoai NOT LIKE '%[^0-9]%' AND LEN(DienThoai) BETWEEN 9 AND 11)
);

CREATE TABLE dbo.KhachHang (
    MaKH      VARCHAR(10)   NOT NULL,
    HoTen     NVARCHAR(100) NOT NULL,
    DienThoai VARCHAR(15)   NOT NULL,
    DiaChi    NVARCHAR(200) NULL,
    CONSTRAINT PK_KhachHang PRIMARY KEY (MaKH),
    CONSTRAINT UQ_KhachHang_DienThoai UNIQUE (DienThoai),
    CONSTRAINT CK_KhachHang_DienThoai CHECK
        (DienThoai NOT LIKE '%[^0-9]%' AND LEN(DienThoai) BETWEEN 9 AND 11)
);

CREATE TABLE dbo.NhanVien (
    MaNV      VARCHAR(10)   NOT NULL,
    HoTen     NVARCHAR(100) NOT NULL,
    ChucVu    NVARCHAR(50)  NOT NULL,
    DienThoai VARCHAR(15)   NOT NULL,
    CONSTRAINT PK_NhanVien PRIMARY KEY (MaNV),
    CONSTRAINT UQ_NhanVien_DienThoai UNIQUE (DienThoai),
    CONSTRAINT CK_NhanVien_DienThoai CHECK
        (DienThoai NOT LIKE '%[^0-9]%' AND LEN(DienThoai) BETWEEN 9 AND 11)
);

CREATE TABLE dbo.SanPham (
    MaSP      VARCHAR(10)    NOT NULL,
    TenSP     NVARCHAR(150)  NOT NULL,
    MaLoai    VARCHAR(10)    NOT NULL,
    DonViTinh NVARCHAR(30)   NOT NULL,
    GiaBan    DECIMAL(18, 2) NOT NULL,
    TrangThai BIT            NOT NULL CONSTRAINT DF_SanPham_TrangThai DEFAULT (1),
    CONSTRAINT PK_SanPham PRIMARY KEY (MaSP),
    CONSTRAINT FK_SanPham_LoaiSanPham FOREIGN KEY (MaLoai)
        REFERENCES dbo.LoaiSanPham(MaLoai),
    CONSTRAINT CK_SanPham_GiaBan CHECK (GiaBan > 0)
);

CREATE TABLE dbo.PhieuNhap (
    MaPN     VARCHAR(10)  NOT NULL,
    NgayNhap DATETIME2(0) NOT NULL CONSTRAINT DF_PhieuNhap_NgayNhap DEFAULT (SYSDATETIME()),
    MaNCC    VARCHAR(10)  NOT NULL,
    MaNV     VARCHAR(10)  NOT NULL,
    CONSTRAINT PK_PhieuNhap PRIMARY KEY (MaPN),
    CONSTRAINT FK_PhieuNhap_NhaCungCap FOREIGN KEY (MaNCC)
        REFERENCES dbo.NhaCungCap(MaNCC),
    CONSTRAINT FK_PhieuNhap_NhanVien FOREIGN KEY (MaNV)
        REFERENCES dbo.NhanVien(MaNV)
);

CREATE TABLE dbo.ChiTietPhieuNhap (
    MaPN       VARCHAR(10)    NOT NULL,
    MaSP       VARCHAR(10)    NOT NULL,
    SoLuong    INT            NOT NULL,
    DonGiaNhap DECIMAL(18, 2) NOT NULL,
    CONSTRAINT PK_ChiTietPhieuNhap PRIMARY KEY (MaPN, MaSP),
    CONSTRAINT FK_CTPN_PhieuNhap FOREIGN KEY (MaPN)
        REFERENCES dbo.PhieuNhap(MaPN),
    CONSTRAINT FK_CTPN_SanPham FOREIGN KEY (MaSP)
        REFERENCES dbo.SanPham(MaSP),
    CONSTRAINT CK_CTPN_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTPN_DonGiaNhap CHECK (DonGiaNhap > 0)
);

CREATE TABLE dbo.HoaDon (
    MaHD         VARCHAR(10)  NOT NULL,
    NgayLap      DATETIME2(0) NOT NULL CONSTRAINT DF_HoaDon_NgayLap DEFAULT (SYSDATETIME()),
    MaNV         VARCHAR(10)  NOT NULL,
    MaKH         VARCHAR(10)  NULL,          -- NULL = khach le khong dang ky
    PhuongThucTT NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_HoaDon PRIMARY KEY (MaHD),
    CONSTRAINT FK_HoaDon_NhanVien FOREIGN KEY (MaNV)
        REFERENCES dbo.NhanVien(MaNV),
    CONSTRAINT FK_HoaDon_KhachHang FOREIGN KEY (MaKH)
        REFERENCES dbo.KhachHang(MaKH),
    CONSTRAINT CK_HoaDon_PhuongThucTT CHECK
        (PhuongThucTT IN (N'Tiền mặt', N'Chuyển khoản', N'QR'))
);

CREATE TABLE dbo.ChiTietHoaDon (
    MaHD      VARCHAR(10)    NOT NULL,
    MaSP      VARCHAR(10)    NOT NULL,
    SoLuong   INT            NOT NULL,
    DonGiaBan DECIMAL(18, 2) NOT NULL,   -- gia tai thoi diem ban, doc lap voi SanPham.GiaBan
    CONSTRAINT PK_ChiTietHoaDon PRIMARY KEY (MaHD, MaSP),
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (MaHD)
        REFERENCES dbo.HoaDon(MaHD),
    CONSTRAINT FK_CTHD_SanPham FOREIGN KEY (MaSP)
        REFERENCES dbo.SanPham(MaSP),
    CONSTRAINT CK_CTHD_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTHD_DonGiaBan CHECK (DonGiaBan > 0)
);
GO

-- 2. CHI MUC CHO KHOA NGOAI

CREATE INDEX IX_SanPham_MaLoai    ON dbo.SanPham(MaLoai);
CREATE INDEX IX_PhieuNhap_MaNCC   ON dbo.PhieuNhap(MaNCC);
CREATE INDEX IX_PhieuNhap_MaNV    ON dbo.PhieuNhap(MaNV);
CREATE INDEX IX_HoaDon_MaNV       ON dbo.HoaDon(MaNV);
CREATE INDEX IX_HoaDon_MaKH       ON dbo.HoaDon(MaKH);
CREATE INDEX IX_HoaDon_NgayLap    ON dbo.HoaDon(NgayLap);
CREATE INDEX IX_CTPN_MaSP         ON dbo.ChiTietPhieuNhap(MaSP) INCLUDE (SoLuong, DonGiaNhap);
CREATE INDEX IX_CTHD_MaSP         ON dbo.ChiTietHoaDon(MaSP)    INCLUDE (SoLuong, DonGiaBan);
GO


-- 3. DU LIEU MAU

INSERT INTO dbo.LoaiSanPham (MaLoai, TenLoai) VALUES
('L01', N'Thực phẩm'),
('L02', N'Đồ uống'),
('L03', N'Hóa mỹ phẩm'),
('L04', N'Đồ gia dụng');

INSERT INTO dbo.NhaCungCap (MaNCC, TenNCC, DienThoai, DiaChi) VALUES
('NCC01', N'Công ty Minh Phát', '0901000001', N'Thành phố Hồ Chí Minh'),
('NCC02', N'Công ty Nước giải khát An Bình', '0901000002', N'Bình Dương'),
('NCC03', N'Công ty Tiêu dùng Việt', '0901000003', N'Đồng Nai');

INSERT INTO dbo.KhachHang (MaKH, HoTen, DienThoai, DiaChi) VALUES
('KH01', N'Nguyễn Minh Anh', '0911000001', N'Quận 1, TP.HCM'),
('KH02', N'Trần Quốc Bảo', '0911000002', N'Quận 3, TP.HCM'),
('KH03', N'Phạm Ngọc Hà', '0911000003', N'Quận 5, TP.HCM');

INSERT INTO dbo.NhanVien (MaNV, HoTen, ChucVu, DienThoai) VALUES
('NV01', N'Nguyễn Văn An', N'Thu ngân', '0922000001'),
('NV02', N'Trần Thị Bình', N'Quản lý', '0922000002'),
('NV03', N'Lê Văn Cường', N'Thủ kho', '0922000003');

INSERT INTO dbo.SanPham (MaSP, TenSP, MaLoai, DonViTinh, GiaBan, TrangThai) VALUES
('SP01', N'Gạo ST25 5kg', 'L01', N'Bao', 150000, 1),
('SP02', N'Mì gói Hảo Hảo', 'L01', N'Gói', 4500, 1),
('SP03', N'Sữa tươi 1L', 'L02', N'Hộp', 35000, 1),
('SP04', N'Nước suối 500ml', 'L02', N'Chai', 6000, 1),
('SP05', N'Nước giặt 3L', 'L03', N'Túi', 125000, 1),
('SP06', N'Nước rửa chén 750ml', 'L03', N'Chai', 32000, 1),
('SP07', N'Giấy vệ sinh 10 cuộn', 'L04', N'Bịch', 68000, 1),
('SP08', N'Ly thủy tinh', 'L04', N'Cái', 25000, 1),
('SP09', N'Bột giặt 2kg', 'L03', N'Túi', 90000, 1),
('SP10', N'Nước ngọt có ga 330ml', 'L02', N'Lon', 10000, 0);  -- da ngung kinh doanh

INSERT INTO dbo.PhieuNhap (MaPN, NgayNhap, MaNCC, MaNV) VALUES
('PN01', '2026-11-01T08:00:00', 'NCC01', 'NV03'),
('PN02', '2026-11-03T09:30:00', 'NCC02', 'NV03'),
('PN03', '2026-11-04T10:15:00', 'NCC03', 'NV03');

INSERT INTO dbo.ChiTietPhieuNhap (MaPN, MaSP, SoLuong, DonGiaNhap) VALUES
('PN01', 'SP01', 30, 120000),
('PN01', 'SP02', 200, 3000),
('PN01', 'SP07', 60, 50000),
('PN01', 'SP08', 40, 15000),
('PN02', 'SP03', 100, 25000),
('PN02', 'SP04', 200, 4000),
('PN02', 'SP10', 50, 7000),
('PN03', 'SP05', 50, 95000),
('PN03', 'SP06', 80, 22000),
('PN03', 'SP09', 30, 70000);

INSERT INTO dbo.HoaDon (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT) VALUES
('HD01', '2026-11-05T09:15:00', 'NV01', 'KH01', N'Tiền mặt'),
('HD02', '2026-11-06T10:20:00', 'NV01', 'KH02', N'Chuyển khoản'),
('HD03', '2026-11-07T18:30:00', 'NV02', NULL,   N'QR');

INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan) VALUES
('HD01', 'SP01', 2, 150000),
('HD01', 'SP02', 10, 4500),
('HD01', 'SP03', 3, 35000),
('HD02', 'SP04', 12, 6000),
('HD02', 'SP05', 1, 125000),
('HD02', 'SP07', 2, 68000),
('HD03', 'SP02', 5, 4500),
('HD03', 'SP03', 2, 35000),
('HD03', 'SP06', 1, 32000),
('HD03', 'SP08', 4, 25000);
GO

-- 4. VIEW TON KHO

CREATE OR ALTER VIEW dbo.v_TonKho AS
WITH Nhap AS (
    SELECT MaSP, SUM(SoLuong) AS TongNhap
    FROM dbo.ChiTietPhieuNhap
    GROUP BY MaSP
),
Ban AS (
    SELECT MaSP, SUM(SoLuong) AS TongBan
    FROM dbo.ChiTietHoaDon
    GROUP BY MaSP
)
SELECT
    sp.MaSP,
    sp.TenSP,
    ISNULL(n.TongNhap, 0) AS TongNhap,
    ISNULL(b.TongBan, 0)  AS TongBan,
    ISNULL(n.TongNhap, 0) - ISNULL(b.TongBan, 0) AS TonKho
FROM dbo.SanPham AS sp
LEFT JOIN Nhap AS n ON sp.MaSP = n.MaSP
LEFT JOIN Ban  AS b ON sp.MaSP = b.MaSP;
GO

-- 5. TRIGGER KIEM TRA NGHIEP VU

-- 5.1. Ban hang: khong ban qua ton kho, khong ban san pham da ngung kinh doanh.
--      Xoa dong ban hang chi lam TANG ton kho nen khong can kiem tra DELETE.
CREATE OR ALTER TRIGGER dbo.trg_CTHD_KiemTraBanHang
ON dbo.ChiTietHoaDon
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    -- Chi chan dong ban MOI (khong chan sua so luong cua dong da ban truoc do).
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.SanPham AS sp ON sp.MaSP = i.MaSP
        WHERE sp.TrangThai = 0
          AND NOT EXISTS (SELECT 1 FROM deleted AS d
                          WHERE d.MaHD = i.MaHD AND d.MaSP = i.MaSP)
    )
        THROW 50003, N'Sản phẩm đã ngừng kinh doanh, không thể bán.', 1;

    IF EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT MaSP FROM inserted) AS x
        WHERE ISNULL((SELECT SUM(n.SoLuong) FROM dbo.ChiTietPhieuNhap AS n WHERE n.MaSP = x.MaSP), 0)
            - ISNULL((SELECT SUM(b.SoLuong) FROM dbo.ChiTietHoaDon    AS b WHERE b.MaSP = x.MaSP), 0) < 0
    )
        THROW 50001, N'Tồn kho không đủ để bán hàng.', 1;
END;
GO

-- 5.2. Nhap hang: sua/xoa dong nhap khong duoc lam ton kho am.
--      Them dong nhap chi lam TANG ton kho nen khong can kiem tra INSERT.
CREATE OR ALTER TRIGGER dbo.trg_CTPN_KiemTraTonKho
ON dbo.ChiTietPhieuNhap
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM (SELECT MaSP FROM deleted UNION SELECT MaSP FROM inserted) AS x
        WHERE ISNULL((SELECT SUM(n.SoLuong) FROM dbo.ChiTietPhieuNhap AS n WHERE n.MaSP = x.MaSP), 0)
            - ISNULL((SELECT SUM(b.SoLuong) FROM dbo.ChiTietHoaDon    AS b WHERE b.MaSP = x.MaSP), 0) < 0
    )
        THROW 50002, N'Không thể thay đổi phiếu nhập vì sẽ làm tồn kho âm.', 1;
END;
GO


-- 6. TRUY VAN THONG KE


-- Q1. Danh sach san pham theo loai
SELECT l.TenLoai, sp.MaSP, sp.TenSP, sp.DonViTinh, sp.GiaBan,
       CASE sp.TrangThai WHEN 1 THEN N'Đang bán' ELSE N'Ngừng bán' END AS TrangThai
FROM dbo.SanPham AS sp
JOIN dbo.LoaiSanPham AS l ON l.MaLoai = sp.MaLoai
ORDER BY l.TenLoai, sp.TenSP;

-- Q2. San pham dang kinh doanh co gia ban > 100.000 dong
SELECT MaSP, TenSP, GiaBan
FROM dbo.SanPham
WHERE TrangThai = 1 AND GiaBan > 100000
ORDER BY GiaBan DESC;

-- Q3. Tim san pham co chu "Sua"
SELECT MaSP, TenSP, GiaBan
FROM dbo.SanPham
WHERE TenSP LIKE N'%Sữa%';

-- Q4. Hoa don kem nhan vien, khach hang va tong tien
SELECT hd.MaHD, hd.NgayLap,
       nv.HoTen AS TenNhanVien,
       ISNULL(kh.HoTen, N'Khách lẻ') AS TenKhachHang,
       hd.PhuongThucTT,
       ISNULL(SUM(ct.SoLuong * ct.DonGiaBan), 0) AS TongTien
FROM dbo.HoaDon AS hd
JOIN dbo.NhanVien AS nv ON nv.MaNV = hd.MaNV
LEFT JOIN dbo.KhachHang AS kh ON kh.MaKH = hd.MaKH
LEFT JOIN dbo.ChiTietHoaDon AS ct ON ct.MaHD = hd.MaHD
GROUP BY hd.MaHD, hd.NgayLap, nv.HoTen, kh.HoTen, hd.PhuongThucTT
ORDER BY hd.MaHD;

-- Q5. Chi tiet hoa don HD01
SELECT ct.MaHD, sp.TenSP, ct.SoLuong, ct.DonGiaBan,
       ct.SoLuong * ct.DonGiaBan AS ThanhTien
FROM dbo.ChiTietHoaDon AS ct
JOIN dbo.SanPham AS sp ON sp.MaSP = ct.MaSP
WHERE ct.MaHD = 'HD01'
ORDER BY sp.MaSP;

-- Q6. Ton kho tat ca san pham
SELECT MaSP, TenSP, TongNhap, TongBan, TonKho
FROM dbo.v_TonKho
ORDER BY MaSP;

-- Q7. San pham dang kinh doanh co ton kho <= 40 (can nhap them)
SELECT t.MaSP, t.TenSP, t.TonKho
FROM dbo.v_TonKho AS t
JOIN dbo.SanPham AS sp ON sp.MaSP = t.MaSP
WHERE sp.TrangThai = 1 AND t.TonKho <= 40
ORDER BY t.TonKho, t.MaSP;

-- Q8. Doanh thu theo ngay
SELECT CAST(hd.NgayLap AS DATE) AS NgayBan,
       COUNT(DISTINCT hd.MaHD) AS SoHoaDon,
       SUM(ct.SoLuong * ct.DonGiaBan) AS DoanhThu
FROM dbo.HoaDon AS hd
JOIN dbo.ChiTietHoaDon AS ct ON ct.MaHD = hd.MaHD
GROUP BY CAST(hd.NgayLap AS DATE)
ORDER BY NgayBan;

-- Q9. Top 3 san pham ban chay (theo so luong, kem doanh thu)
--     WITH TIES: neu dong hang o vi tri thu 3 thi lay ca cac san pham dong hang.
SELECT TOP (3) WITH TIES
       sp.MaSP, sp.TenSP,
       SUM(ct.SoLuong) AS TongSoLuongBan,
       SUM(ct.SoLuong * ct.DonGiaBan) AS DoanhThu
FROM dbo.ChiTietHoaDon AS ct
JOIN dbo.SanPham AS sp ON sp.MaSP = ct.MaSP
GROUP BY sp.MaSP, sp.TenSP
ORDER BY TongSoLuongBan DESC;

-- Q10. Loi nhuan gop theo san pham da ban
--      Gia von = don gia nhap binh quan gia quyen = SUM(SL * DonGiaNhap) / SUM(SL).
WITH GiaVon AS (
    SELECT MaSP,
           SUM(SoLuong * DonGiaNhap) / SUM(SoLuong) AS GiaVonBinhQuan
    FROM dbo.ChiTietPhieuNhap
    GROUP BY MaSP
),
DaBan AS (
    SELECT MaSP,
           SUM(SoLuong) AS SoLuongBan,
           SUM(SoLuong * DonGiaBan) AS DoanhThu
    FROM dbo.ChiTietHoaDon
    GROUP BY MaSP
)
SELECT sp.MaSP, sp.TenSP, b.SoLuongBan, b.DoanhThu,
       CAST(b.SoLuongBan * g.GiaVonBinhQuan AS DECIMAL(18, 2)) AS GiaVonHangBan,
       CAST(b.DoanhThu - b.SoLuongBan * g.GiaVonBinhQuan AS DECIMAL(18, 2)) AS LoiNhuanGop
FROM DaBan AS b
JOIN GiaVon AS g ON g.MaSP = b.MaSP
JOIN dbo.SanPham AS sp ON sp.MaSP = b.MaSP
ORDER BY LoiNhuanGop DESC, sp.MaSP;

-- Q11. Tong chi tieu cua tung khach hang (ke ca khach chua mua)
SELECT kh.MaKH, kh.HoTen,
       COUNT(DISTINCT hd.MaHD) AS SoHoaDon,
       ISNULL(SUM(ct.SoLuong * ct.DonGiaBan), 0) AS TongChiTieu
FROM dbo.KhachHang AS kh
LEFT JOIN dbo.HoaDon AS hd ON hd.MaKH = kh.MaKH
LEFT JOIN dbo.ChiTietHoaDon AS ct ON ct.MaHD = hd.MaHD
GROUP BY kh.MaKH, kh.HoTen
ORDER BY TongChiTieu DESC, kh.MaKH;

-- Q12. San pham chua tung duoc ban
SELECT sp.MaSP, sp.TenSP
FROM dbo.SanPham AS sp
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.ChiTietHoaDon AS ct WHERE ct.MaSP = sp.MaSP
)
ORDER BY sp.MaSP;

-- Q13. Tong gia tri nhap hang theo nha cung cap
SELECT ncc.MaNCC, ncc.TenNCC,
       COUNT(DISTINCT pn.MaPN) AS SoPhieuNhap,
       ISNULL(SUM(ct.SoLuong * ct.DonGiaNhap), 0) AS TongGiaTriNhap
FROM dbo.NhaCungCap AS ncc
LEFT JOIN dbo.PhieuNhap AS pn ON pn.MaNCC = ncc.MaNCC
LEFT JOIN dbo.ChiTietPhieuNhap AS ct ON ct.MaPN = pn.MaPN
GROUP BY ncc.MaNCC, ncc.TenNCC
ORDER BY TongGiaTriNhap DESC, ncc.MaNCC;

-- Q14. Hieu suat ban hang theo nhan vien (ke ca nhan vien chua lap hoa don)
SELECT nv.MaNV, nv.HoTen, nv.ChucVu,
       COUNT(DISTINCT hd.MaHD) AS SoHoaDon,
       ISNULL(SUM(ct.SoLuong * ct.DonGiaBan), 0) AS DoanhThu
FROM dbo.NhanVien AS nv
LEFT JOIN dbo.HoaDon AS hd ON hd.MaNV = nv.MaNV
LEFT JOIN dbo.ChiTietHoaDon AS ct ON ct.MaHD = hd.MaHD
GROUP BY nv.MaNV, nv.HoTen, nv.ChucVu
ORDER BY DoanhThu DESC, nv.MaNV;

-- Q15. Hoa don co tong tien tren 300.000 dong
SELECT hd.MaHD, SUM(ct.SoLuong * ct.DonGiaBan) AS TongTien
FROM dbo.HoaDon AS hd
JOIN dbo.ChiTietHoaDon AS ct ON ct.MaHD = hd.MaHD
GROUP BY hd.MaHD
HAVING SUM(ct.SoLuong * ct.DonGiaBan) > 300000
ORDER BY TongTien DESC;

-- Q16. Thong ke so luong san pham theo loai
SELECT l.MaLoai, l.TenLoai, COUNT(sp.MaSP) AS SoSanPham
FROM dbo.LoaiSanPham AS l
LEFT JOIN dbo.SanPham AS sp ON sp.MaLoai = l.MaLoai
GROUP BY l.MaLoai, l.TenLoai
ORDER BY l.MaLoai;

-- Q17. Kiem tra tong so ban ghi va tong doanh thu
SELECT
    (SELECT COUNT(*) FROM dbo.SanPham)       AS SoSanPham,
    (SELECT COUNT(*) FROM dbo.HoaDon)        AS SoHoaDon,
    (SELECT COUNT(*) FROM dbo.ChiTietHoaDon) AS SoDongChiTietBan,
    (SELECT SUM(SoLuong * DonGiaBan) FROM dbo.ChiTietHoaDon) AS TongDoanhThu;
GO


-- 7. KIEM THU RANG BUOC

SET NOCOUNT ON;
DECLARE @KetQua TABLE (
    STT       INT IDENTITY(1, 1),
    CaKiemThu NVARCHAR(200),
    KetQua    NVARCHAR(10),
    ThongBao  NVARCHAR(2048)
);

-- 7.1. Ban SP09 31 cai trong khi ton kho chi con 30 -> trigger 50001
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.HoaDon (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT)
    VALUES ('HDTEST', '2026-11-08T09:00:00', 'NV01', NULL, N'Tiền mặt');
    INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES ('HDTEST', 'SP09', 31, 90000);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Bán vượt tồn kho (SP09: 31 > 30)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Bán vượt tồn kho (SP09: 31 > 30)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.2. Sua so luong da ban cua SP01 trong HD01 len 100 (ton chi 30) -> trigger 50001
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.ChiTietHoaDon SET SoLuong = 100 WHERE MaHD = 'HD01' AND MaSP = 'SP01';
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Sửa số lượng bán vượt tồn kho', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Sửa số lượng bán vượt tồn kho', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.3. Ban san pham da ngung kinh doanh (SP10) -> trigger 50003
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES ('HD01', 'SP10', 1, 10000);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Bán sản phẩm ngừng kinh doanh (SP10)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Bán sản phẩm ngừng kinh doanh (SP10)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.4. Xoa dong nhap SP01 cua PN01 (da ban 2 cai) -> trigger 50002
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.ChiTietPhieuNhap WHERE MaPN = 'PN01' AND MaSP = 'SP01';
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Xóa phiếu nhập làm tồn kho âm', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Xóa phiếu nhập làm tồn kho âm', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.5. So luong ban = 0 -> CHECK CK_CTHD_SoLuong
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES ('HD02', 'SP01', 0, 150000);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Số lượng bán = 0 (CHECK)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Số lượng bán = 0 (CHECK)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.6. Ban san pham khong ton tai -> FOREIGN KEY FK_CTHD_SanPham
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES ('HD02', 'SP99', 1, 10000);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Mã sản phẩm không tồn tại (FK)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Mã sản phẩm không tồn tại (FK)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.7. Phuong thuc thanh toan khong hop le -> CHECK CK_HoaDon_PhuongThucTT
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.HoaDon (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT)
    VALUES ('HDTEST', '2026-11-08T09:00:00', 'NV01', NULL, N'Thẻ cào');
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Phương thức thanh toán sai (CHECK)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Phương thức thanh toán sai (CHECK)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.8. Trung so dien thoai khach hang -> UNIQUE UQ_KhachHang_DienThoai
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.KhachHang (MaKH, HoTen, DienThoai, DiaChi)
    VALUES ('KH99', N'Khách thử', '0911000001', NULL);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Trùng số điện thoại khách hàng (UNIQUE)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Trùng số điện thoại khách hàng (UNIQUE)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

-- 7.9. So dien thoai chua chu cai -> CHECK CK_KhachHang_DienThoai
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.KhachHang (MaKH, HoTen, DienThoai, DiaChi)
    VALUES ('KH99', N'Khách thử', '09ABC12345', NULL);
    ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Số điện thoại sai định dạng (CHECK)', N'KHÔNG ĐẠT', N'Không bị chặn');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    INSERT INTO @KetQua VALUES (N'Số điện thoại sai định dạng (CHECK)', N'ĐẠT', ERROR_MESSAGE());
END CATCH;

SELECT STT, CaKiemThu, KetQua, ThongBao FROM @KetQua ORDER BY STT;
GO

-- 8. DEMO GIAO DICH BAN HANG HOP LE
--    Ban 1 bao gao SP01: thanh cong, ton kho giam tu 28 xuong 27.
--    Cuoi cung ROLLBACK de giu nguyen du lieu mau.

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.HoaDon (MaHD, NgayLap, MaNV, MaKH, PhuongThucTT)
    VALUES ('HD04', '2026-11-08T09:00:00', 'NV01', 'KH01', N'Tiền mặt');
    INSERT INTO dbo.ChiTietHoaDon (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES ('HD04', 'SP01', 1, 150000);
    SELECT N'Trong giao dịch' AS ThoiDiem, MaSP, TenSP, TonKho
    FROM dbo.v_TonKho WHERE MaSP = 'SP01';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Sau ROLLBACK' AS ThoiDiem, MaSP, TenSP, TonKho
FROM dbo.v_TonKho WHERE MaSP = 'SP01';
GO
