/*
    Dieu kien: da chay QL_SieuThi.sql (tao database QLSieuThi).
*/
IF DB_ID(N'QLSieuThi') IS NULL
BEGIN
    RAISERROR(N'Chua co database QLSieuThi. Hay chay 00_QL_SieuThi_Phan1_SQLServer.sql truoc.', 16, 1);
    SET NOEXEC ON;   -- bo qua phan con lai cua script
END;
GO
USE QLSieuThi;
GO
SET NOCOUNT ON;

-- A. KIEM TRA DU LIEU GOC
SELECT N'A - Du lieu ban dau' AS Buoc,
       (SELECT COUNT(*) FROM dbo.HoaDon) AS SoHoaDon,
       (SELECT COUNT(*) FROM dbo.ChiTietHoaDon) AS SoDongChiTiet,
       (SELECT SUM(SoLuong * DonGiaBan) FROM dbo.ChiTietHoaDon) AS TongDoanhThu;

-- B. XUAT DU LIEU QUAN HE THANH CAU TRUC XML PHAN CAP
-- FOR XML PATH: tao phan tu; [@MaHD] tao thuoc tinh;
-- TYPE: tra ve XML co kieu; ROOT: them phan tu goc.
IF OBJECT_ID('tempdb..#XmlDemo') IS NOT NULL
    DROP TABLE #XmlDemo;
CREATE TABLE #XmlDemo (TaiLieu XML NOT NULL);

INSERT INTO #XmlDemo(TaiLieu)
SELECT (
    SELECT
        RTRIM(hd.MaHD) AS [@MaHD],
        CONVERT(VARCHAR(19), hd.NgayLap, 126) AS [NgayLap],
        nv.HoTen AS [NhanVien],
        ISNULL(kh.HoTen, N'Khách lẻ') AS [KhachHang],
        hd.PhuongThucTT AS [PhuongThucTT],
        (
            SELECT
                RTRIM(ct.MaSP) AS [@MaSP],
                sp.TenSP AS [TenSP],
                ct.SoLuong AS [SoLuong],
                ct.DonGiaBan AS [DonGiaBan],
                ct.SoLuong * ct.DonGiaBan AS [ThanhTien]
            FROM dbo.ChiTietHoaDon AS ct
            INNER JOIN dbo.SanPham AS sp ON sp.MaSP = ct.MaSP
            WHERE ct.MaHD = hd.MaHD
            ORDER BY ct.MaSP
            FOR XML PATH('SanPham'), TYPE
        ) AS [ChiTiet],
        (
            SELECT SUM(ct2.SoLuong * ct2.DonGiaBan)
            FROM dbo.ChiTietHoaDon AS ct2
            WHERE ct2.MaHD = hd.MaHD
        ) AS [TongTien]
    FROM dbo.HoaDon AS hd
    INNER JOIN dbo.NhanVien AS nv ON nv.MaNV = hd.MaNV
    LEFT JOIN dbo.KhachHang AS kh ON kh.MaKH = hd.MaKH
    ORDER BY hd.MaHD
    FOR XML PATH('HoaDon'), ROOT('DanhSachHoaDon'), TYPE
);

SELECT N'B - Toan bo XML hoa don' AS Buoc, TaiLieu
FROM #XmlDemo;

-- C. QUERY(): TRICH RA MOT NHANH XML
SELECT N'C - Chi hoa don HD01' AS Buoc,
       TaiLieu.query('/DanhSachHoaDon/HoaDon[@MaHD="HD01"]') AS XML_HD01
FROM #XmlDemo;

-- D. EXIST(): KIEM TRA CO SAN PHAM SP01 TRONG XML KHONG?
SELECT N'D - Co SP01?' AS Buoc,
       TaiLieu.exist('/DanhSachHoaDon/HoaDon/ChiTiet/SanPham[@MaSP="SP01"]') AS CoSP01
FROM #XmlDemo;

-- E. VALUE(): DEM SO HOA DON, LAY MA HOA DON DAU TIEN
SELECT N'E - Gia tri don' AS Buoc,
       TaiLieu.value('count(/DanhSachHoaDon/HoaDon)', 'int') AS SoHoaDon,
       TaiLieu.value('(/DanhSachHoaDon/HoaDon/@MaHD)[1]', 'varchar(10)') AS MaHoaDonDau
FROM #XmlDemo;

-- E2. XQUERY FLWOR (muc 13.5.2): hoa don co tong tien > 300.000 dong
-- SQL Server ho tro for / let / where / order by / return trong query().
SELECT N'E2 - FLWOR: hoa don > 300.000' AS Buoc,
       TaiLieu.query('
           for $h in /DanhSachHoaDon/HoaDon
           where ($h/TongTien)[1] > 300000
           order by ($h/@MaHD)[1]
           return <HoaDonLon MaHD="{($h/@MaHD)[1]}">{ $h/TongTien }</HoaDonLon>
       ') AS KetQuaFLWOR
FROM #XmlDemo;

-- F. NODES() + VALUE(): CHUYEN XML TRO LAI DANG BANG QUAN HE
SELECT
    H.N.value('(@MaHD)[1]', 'varchar(10)') AS MaHD,
    S.N.value('(@MaSP)[1]', 'varchar(10)') AS MaSP,
    S.N.value('(TenSP/text())[1]', 'nvarchar(150)') AS TenSP,
    S.N.value('(SoLuong/text())[1]', 'int') AS SoLuong,
    S.N.value('(DonGiaBan/text())[1]', 'decimal(18,2)') AS DonGiaBan,
    S.N.value('(ThanhTien/text())[1]', 'decimal(18,2)') AS ThanhTien
FROM #XmlDemo AS X
CROSS APPLY X.TaiLieu.nodes('/DanhSachHoaDon/HoaDon') AS H(N)
CROSS APPLY H.N.nodes('ChiTiet/SanPham') AS S(N)
ORDER BY MaHD, MaSP;

-- G. KIEM TRA KET QUA XML SAU KHI CHUYEN DOI
SELECT N'G - Tong hop tu XML' AS Buoc,
       COUNT(*) AS SoDongChiTiet,
       SUM(S.N.value('(ThanhTien/text())[1]', 'decimal(18,2)')) AS TongDoanhThu
FROM #XmlDemo AS X
CROSS APPLY X.TaiLieu.nodes('/DanhSachHoaDon/HoaDon/ChiTiet/SanPham') AS S(N);

-- H. KHONG XOA #XmlDemo TAI DAY DE CO THE TU CHAY LAI C, D, E, F, G.
-- Chi dong cua so query hoac dung DROP TABLE #XmlDemo khi khong can.
GO
SET NOEXEC OFF;
GO
