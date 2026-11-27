"""
KiemTra_XML.py - Kiem dinh tai lieu XML hoa don (Chuong 13, muc 13.3).

Voi moi tep XML mau, chuong trinh kiem tra 4 muc:
  1. Well-formed : dung cu phap XML.
  2. DTD valid   : thoa HoaDon.dtd (chi kiem tra cau truc).
  3. XSD valid   : thoa HoaDon.xsd (cau truc + kieu du lieu + rang buoc khoa).
  4. Nghiep vu   : ThanhTien = SoLuong x DonGiaBan va TongTien = tong ThanhTien
                   (XSD khong the hien duoc cong thuc nay).

Cai dat:  python -m pip install lxml
Chay:     python KiemTra_XML.py
"""

import sys
from decimal import Decimal, InvalidOperation
from pathlib import Path

try:
    from lxml import etree
except ImportError:
    sys.exit("Chua cai thu vien lxml. Hay chay: python -m pip install lxml")

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

THU_MUC = Path(__file__).resolve().parent
TEP_DTD = THU_MUC / "HoaDon.dtd"
TEP_XSD = THU_MUC / "HoaDon.xsd"
TEP_XML = ["Mau_HoaDon_HopLe.xml", "Mau_HoaDon_SaiSoLuong.xml"]


def so(phan_tu, ten):
    """Doc gia tri so cua phan tu con; tra ve None neu khong doc duoc."""
    try:
        return Decimal(phan_tu.findtext(ten, default="").strip())
    except InvalidOperation:
        return None


def kiem_tra_nghiep_vu(cay):
    """Tra ve danh sach loi tinh toan tien trong tai lieu."""
    loi = []
    for hd in cay.getroot().iter("HoaDon"):
        ma_hd = hd.get("MaHD")
        tong = Decimal(0)
        for sp in hd.iter("SanPham"):
            sl, gia, tt = so(sp, "SoLuong"), so(sp, "DonGiaBan"), so(sp, "ThanhTien")
            if None in (sl, gia, tt):
                loi.append(f"{ma_hd}/{sp.get('MaSP')}: gia tri so khong hop le")
                continue
            if sl * gia != tt:
                loi.append(f"{ma_hd}/{sp.get('MaSP')}: ThanhTien {tt} != {sl} x {gia}")
            tong += tt
        tong_ghi = so(hd, "TongTien")
        if tong_ghi != tong:
            loi.append(f"{ma_hd}: TongTien {tong_ghi} != tong ThanhTien {tong}")
    return loi


def danh_dau(dat):
    return "Có   " if dat else "Không"


def main():
    dtd = etree.DTD(str(TEP_DTD))
    xsd = etree.XMLSchema(etree.parse(str(TEP_XSD)))

    bang = []
    for ten in TEP_XML:
        print("=" * 72)
        print(f"Tệp: {ten}")
        try:
            cay = etree.parse(str(THU_MUC / ten))
        except etree.XMLSyntaxError as e:
            print(f"  [1] Well-formed : KHÔNG - {e}")
            bang.append((ten, False, False, False, False))
            continue
        print("  [1] Well-formed : Có")

        dtd_ok = dtd.validate(cay)
        print(f"  [2] DTD valid   : {danh_dau(dtd_ok)}")
        for e in dtd.error_log.filter_from_errors():
            print(f"        dòng {e.line}: {e.message}")

        xsd_ok = xsd.validate(cay)
        print(f"  [3] XSD valid   : {danh_dau(xsd_ok)}")
        for e in xsd.error_log.filter_from_errors():
            print(f"        dòng {e.line}: {e.message}")

        loi_nv = kiem_tra_nghiep_vu(cay)
        print(f"  [4] Nghiệp vụ   : {danh_dau(not loi_nv)}")
        for l in loi_nv:
            print(f"        {l}")

        bang.append((ten, True, dtd_ok, xsd_ok, not loi_nv))

    print("=" * 72)
    print("TỔNG HỢP")
    print(f"{'Tệp XML':<30}{'Well-formed':<13}{'DTD':<8}{'XSD':<8}{'Nghiệp vụ'}")
    for ten, wf, d, x, nv in bang:
        print(f"{ten:<30}{danh_dau(wf):<13}{danh_dau(d):<8}{danh_dau(x):<8}{danh_dau(nv)}")


if __name__ == "__main__":
    main()
