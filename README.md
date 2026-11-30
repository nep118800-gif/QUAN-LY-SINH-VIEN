# Quản lý sinh viên (SQL Server)

Đồ án môn Cơ sở dữ liệu – Phần 1.

- **Giảng viên hướng dẫn:** Nguyễn Thị Tuyết Hải
- **Sinh viên thực hiện** 
    - Nguyễn Minh An      - N24DCCN001   
    - Nguyễn Thị Ánh Hồng - N24DCCN031
    - Bùi Đức Hoàng Phúc  - N24DCCN060
    - Vũ Đại Việt         - N24DCCN091
- **Công cụ:** SQL Server, SSMS

## 1. Giới thiệu

Hệ thống quản lý sinh viên gồm 4 phần:

1. Sinh viên
2. Môn học và khoa
3. Giảng viên và lớp học
4. Đăng ký môn học và kết quả

## 2. Cấu trúc repo

```
├── README.md
├── QLSinhVien.sql     # Tạo CSDL và các bảng
├── InsertData.sql     # Thêm dữ liệu mẫu
├── Queries.sql       # Các câu truy vấn (4 phần)
└── images/            # Ảnh kết quả chạy
```

## 3. Hướng dẫn chạy

Mở SSMS và chạy lần lượt:

1. `QLSinhVien.sql` (lưu ý: file này **xóa và tạo lại** CSDL `QLSinhVien`)
2. `InsertData.sql`
3. `Queries.sql`

## 4. Sơ đồ ERD
<img width="2079" height="1277" alt="image" src="https://github.com/user-attachments/assets/f6e7e13c-8d8d-4758-9594-953728ae6efa" />

## 5. Mô hình quan hệ

Khóa chính được <ins>gạch chân</ins>, khóa ngoại được *in nghiêng*.

- Khoa(<ins>MaKhoa</ins>, TenKhoa, NamThanhLap, SDT)
- MonHoc(<ins>MaMH</ins>, TenMH, SoTinChi, *MaKhoa*)
- GiangVien(<ins>MaGV</ins>, HoTen, NgaySinh, GioiTinh, HocVi, Email, *MaKhoa*)
- Lop(<ins>MaLop</ins>, TenLop, KhoaHoc, *MaKhoa*, *MaGVCN*)
- SinhVien(<ins>MaSV</ins>, HoTen, NgaySinh, GioiTinh, DiaChi, Email, SDT, *MaLop*)
- LopHocPhan(<ins>MaLHP</ins>, *MaMH*, *MaGV*, HocKy, NamHoc, PhongHoc, SiSoToiDa)
- DangKy(<ins>*MaSV*</ins>, <ins>*MaLHP*</ins>, NgayDangKy)
- KetQua(<ins>*MaSV*</ins>, <ins>*MaLHP*</ins>, DiemCC, DiemGK, DiemCK, DiemTK)


(Dấu `*` là khóa ngoại. Khóa chính của `DangKy` và `KetQua` là cặp `(MaSV, MaLHP)`.)

| Bảng | Khóa chính | Khóa ngoại |
|---|---|---|
| Khoa | MaKhoa | – |
| MonHoc | MaMH | MaKhoa → Khoa |
| GiangVien | MaGV | MaKhoa → Khoa |
| Lop | MaLop | MaKhoa → Khoa, MaGVCN → GiangVien |
| SinhVien | MaSV | MaLop → Lop |
| LopHocPhan | MaLHP | MaMH → MonHoc, MaGV → GiangVien |
| DangKy | (MaSV, MaLHP) | MaSV → SinhVien, MaLHP → LopHocPhan |
| KetQua | (MaSV, MaLHP) | (MaSV, MaLHP) → DangKy |

## 6. Chuẩn hóa

### Bảng ban đầu (chưa chuẩn hóa)

```
DangKyMon(MaSV, HoTenSV, NgaySinh, MaLop, TenLop, KhoaHoc, MaKhoa, TenKhoa,
          MaLHP, MaMH, TenMH, SoTinChi, MaGV, HoTenGV, HocKy, NamHoc,
          NgayDangKy, DiemCC, DiemGK, DiemCK)
```

Khóa chính: `(MaSV, MaLHP)`.

### 1NF
Mọi thuộc tính đều nguyên tử, không có nhóm lặp (mỗi dòng là một lượt đăng ký của một sinh viên vào một lớp học phần; các điểm thành phần là các cột riêng).

### 2NF – loại phụ thuộc một phần vào khóa
Các phụ thuộc hàm chỉ phụ thuộc một phần khóa `(MaSV, MaLHP)`:
- `MaSV → HoTenSV, NgaySinh, MaLop, TenLop, KhoaHoc, MaKhoa, TenKhoa`
- `MaLHP → MaMH, TenMH, SoTinChi, MaGV, HoTenGV, HocKy, NamHoc`

Tách thành:
- `SinhVien(MaSV, ...)`
- `LopHocPhan(MaLHP, ...)`
- `DangKy(MaSV, MaLHP, NgayDangKy)` và `KetQua(MaSV, MaLHP, DiemCC, DiemGK, DiemCK)`

### 3NF – loại phụ thuộc bắc cầu
- `MaLop → TenLop, KhoaHoc, MaKhoa, MaGVCN` → tách bảng `Lop`
- `MaKhoa → TenKhoa, NamThanhLap, SDT` → tách bảng `Khoa`
- `MaMH → TenMH, SoTinChi, MaKhoa` → tách bảng `MonHoc`
- `MaGV → HoTen, NgaySinh, GioiTinh, HocVi, Email, MaKhoa` → tách bảng `GiangVien`

### Kết quả
8 bảng `Khoa`, `MonHoc`, `GiangVien`, `Lop`, `SinhVien`, `LopHocPhan`, `DangKy`, `KetQua`. Ở mỗi bảng, mọi thuộc tính không khóa chỉ phụ thuộc vào khóa chính nên đạt **3NF** (các vế trái của phụ thuộc hàm đều là khóa nên cũng đạt BCNF).

**Ghi chú:** `DiemTK` là cột tính toán (`DiemCC*0.1 + DiemGK*0.3 + DiemCK*0.6`), không lưu dữ liệu dư thừa.

## 7. Các câu truy vấn

File `Queries.sql` gồm 4 phần, kèm view `vw_DiemTBSV` (điểm trung bình theo tín chỉ):

| Phần | Nội dung | Kỹ thuật sử dụng |
|---|---|---|
| 1. Sinh viên | Tìm kiếm, lọc theo giới tính/ngày sinh/khoa, thống kê, xếp hạng | `LIKE`, `BETWEEN`, `GROUP BY`, `RANK()`, subquery |
| 2. Môn học và khoa | Số môn theo khoa, môn nhiều tín chỉ, khoa chưa có môn | `JOIN`, `HAVING`, `NOT EXISTS`, `TOP WITH TIES` |
| 3. Giảng viên và lớp | Sĩ số lớp, giảng viên chủ nhiệm, giảng viên chưa phân công | `LEFT JOIN`, subquery, `RANK()` |
| 4. Đăng ký và kết quả | Đăng ký theo học kỳ, điểm trung bình, đạt/không đạt | `CASE`, view, chia (`NOT EXISTS` lồng), `RANK() OVER (PARTITION BY ...)` |

Ảnh kết quả một số câu tiêu biểu:

| Yêu cầu | Ảnh kết quả |
|---|---|
| Số lượng sinh viên theo từng lớp |<img width="293" height="205" alt="image" src="https://github.com/user-attachments/assets/910454b3-db49-4c0a-85bd-3b1d23d8425e" />|
| Xếp hạng sinh viên theo điểm trung bình |<img width="302" height="380" alt="image" src="https://github.com/user-attachments/assets/a8159538-63ac-40c9-9684-5675134d8e74" />|
| Sinh viên có kết quả tốt nhất trong từng khoa |<img width="415" height="170" alt="image" src="https://github.com/user-attachments/assets/707f40e1-5652-4492-b515-5d8fd1a707b9" />|

## 8. Demo

🎥 Video demo: https://drive.google.com/file/d/155QMf0f3af_7Bt0SuuK-TI_yH9oUZMkk/view?usp=drive_link

📊 powerpoint trình bày: https://www.canva.com/design/DAHbiQNaZxQ/JKVSxORXhUvBff3a5LTT2A/edit?fbclid=IwY2xjawVuQ3tleHRuA2FlbQIxMABwZG9mBWJyaWQRMU1aT2pLdnpWeE9pVXN6NDRzcnRjBmFwcF9pZBAyMjIwMzkxNzg4MjAwODkyAAEfm2WQ7Qcy0y_2Getv7TKGSFcPVAT_gGhOuPPNZbBJCQzk1ecQwcOCkzeARuk_aem_qRMgH9zhYKMuSoeNnYpcwA
