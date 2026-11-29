-- CẢNH BÁO: Xóa và tạo lại CSDL demo QLSinhVien; sao lưu trước khi chạy.
USE master;
GO
IF DB_ID('QLSinhVien') IS NOT NULL
BEGIN
    ALTER DATABASE QLSinhVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLSinhVien;
END
GO
CREATE DATABASE QLSinhVien;
GO
USE QLSinhVien;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

/* ---------- KHOA & MÔN HỌC ---------- */
CREATE TABLE Khoa (
    MaKhoa        VARCHAR(10)   NOT NULL PRIMARY KEY,
    TenKhoa       NVARCHAR(100) NOT NULL UNIQUE,
    NamThanhLap   INT           NULL CHECK (NamThanhLap >= 1900),
    SDT           VARCHAR(15)   NULL
);

CREATE TABLE MonHoc (
    MaMH      VARCHAR(10)   NOT NULL PRIMARY KEY,
    TenMH     NVARCHAR(150) NOT NULL,
    SoTinChi  INT           NOT NULL CHECK (SoTinChi BETWEEN 1 AND 6),
    MaKhoa    VARCHAR(10)   NOT NULL,
    CONSTRAINT FK_MonHoc_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)
);

/* ---------- GIẢNG VIÊN  ---------- */
CREATE TABLE GiangVien (
    MaGV      VARCHAR(10)   NOT NULL PRIMARY KEY,
    HoTen     NVARCHAR(100) NOT NULL,
    NgaySinh  DATE          NULL,
    GioiTinh  NVARCHAR(3)   NOT NULL CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    HocVi     NVARCHAR(30)  NULL,              
    Email     VARCHAR(100)  NULL,
    MaKhoa    VARCHAR(10)   NOT NULL,
    CONSTRAINT FK_GiangVien_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa)
);

/* ---------- SINH VIÊN ---------- */
CREATE TABLE Lop (
    MaLop    VARCHAR(10)  NOT NULL PRIMARY KEY,
    TenLop   NVARCHAR(50) NOT NULL,
    KhoaHoc  INT          NOT NULL,            
    MaKhoa   VARCHAR(10)  NOT NULL,
    MaGVCN   VARCHAR(10)  NULL,               
    CONSTRAINT FK_Lop_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa),
    CONSTRAINT FK_Lop_GVCN FOREIGN KEY (MaGVCN) REFERENCES GiangVien(MaGV)
);

CREATE TABLE SinhVien (
    MaSV      VARCHAR(10)   NOT NULL PRIMARY KEY,
    HoTen     NVARCHAR(100) NOT NULL,
    NgaySinh  DATE          NOT NULL,
    GioiTinh  NVARCHAR(3)   NOT NULL CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    DiaChi    NVARCHAR(200) NULL,
    Email     VARCHAR(100)  NULL,
    SDT       VARCHAR(15)   NULL,
    MaLop     VARCHAR(10)   NOT NULL,
    CONSTRAINT FK_SinhVien_Lop FOREIGN KEY (MaLop) REFERENCES Lop(MaLop)
);

/* ---------- GIẢNG VIÊN & LỚP HỌC PHẦN ---------- */

CREATE TABLE LopHocPhan (
    MaLHP      VARCHAR(10)  NOT NULL PRIMARY KEY,
    MaMH       VARCHAR(10)  NOT NULL,
    MaGV       VARCHAR(10)  NOT NULL,
    HocKy      INT          NOT NULL CHECK (HocKy IN (1, 2, 3)),
    NamHoc     VARCHAR(9)   NOT NULL,          
    PhongHoc   VARCHAR(10)  NULL,
    SiSoToiDa  INT          NOT NULL DEFAULT 60 CHECK (SiSoToiDa > 0),
    CONSTRAINT CK_LHP_NamHoc CHECK (
        NamHoc LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'
        AND TRY_CONVERT(INT, LEFT(NamHoc, 4)) IS NOT NULL
        AND TRY_CONVERT(INT, RIGHT(NamHoc, 4)) IS NOT NULL
        AND TRY_CONVERT(INT, RIGHT(NamHoc, 4)) = TRY_CONVERT(INT, LEFT(NamHoc, 4)) + 1
    ),
    CONSTRAINT FK_LHP_MonHoc   FOREIGN KEY (MaMH) REFERENCES MonHoc(MaMH),
    CONSTRAINT FK_LHP_GiangVien FOREIGN KEY (MaGV) REFERENCES GiangVien(MaGV)
);

/* ---------- ĐĂNG KÝ MÔN HỌC & KẾT QUẢ ---------- */
CREATE TABLE DangKy (
    MaSV        VARCHAR(10) NOT NULL,
    MaLHP       VARCHAR(10) NOT NULL,
    NgayDangKy  DATE        NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_DangKy PRIMARY KEY (MaSV, MaLHP),
    CONSTRAINT FK_DangKy_SV  FOREIGN KEY (MaSV)  REFERENCES SinhVien(MaSV),
    CONSTRAINT FK_DangKy_LHP FOREIGN KEY (MaLHP) REFERENCES LopHocPhan(MaLHP)
);

CREATE TABLE KetQua (
    MaSV    VARCHAR(10)  NOT NULL,
    MaLHP   VARCHAR(10)  NOT NULL,
    DiemCC  DECIMAL(4,2) NULL CHECK (DiemCC BETWEEN 0 AND 10),   
    DiemGK  DECIMAL(4,2) NULL CHECK (DiemGK BETWEEN 0 AND 10),  
    DiemCK  DECIMAL(4,2) NULL CHECK (DiemCK BETWEEN 0 AND 10),   
    DiemTK  AS CAST(ROUND(DiemCC*0.1 + DiemGK*0.3 + DiemCK*0.6, 2) AS DECIMAL(4,2)) PERSISTED,
    CONSTRAINT PK_KetQua PRIMARY KEY (MaSV, MaLHP),
    CONSTRAINT FK_KetQua_DangKy FOREIGN KEY (MaSV, MaLHP) REFERENCES DangKy(MaSV, MaLHP)
);
GO

/* ---------- INDEX ---------- */
CREATE UNIQUE INDEX UX_SinhVien_Email ON dbo.SinhVien(Email) WHERE Email IS NOT NULL;
CREATE UNIQUE INDEX UX_GiangVien_Email ON dbo.GiangVien(Email) WHERE Email IS NOT NULL;
CREATE INDEX IX_SinhVien_MaLop ON dbo.SinhVien(MaLop);
CREATE INDEX IX_MonHoc_MaKhoa ON dbo.MonHoc(MaKhoa);
CREATE INDEX IX_GiangVien_MaKhoa ON dbo.GiangVien(MaKhoa);
CREATE INDEX IX_Lop_MaKhoa ON dbo.Lop(MaKhoa);
CREATE INDEX IX_Lop_MaGVCN ON dbo.Lop(MaGVCN);
CREATE INDEX IX_LopHocPhan_MaMH ON dbo.LopHocPhan(MaMH);
CREATE INDEX IX_LopHocPhan_MaGV ON dbo.LopHocPhan(MaGV);
CREATE INDEX IX_DangKy_MaLHP ON dbo.DangKy(MaLHP);
CREATE INDEX IX_KetQua_MaLHP ON dbo.KetQua(MaLHP);
GO

/* ---------- KIỂM SOÁT SĨ SỐ ---------- */
-- Kiểm tra theo tập bản ghi, kể cả INSERT/UPDATE nhiều dòng.
-- Khóa lớp và phạm vi đăng ký trong giao dịch.
-- Nếu xảy ra deadlock, giao dịch bị hủy cần được chạy lại.
CREATE TRIGGER dbo.TR_DangKy_KiemTraSiSo
ON dbo.DangKy
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT MaLHP FROM inserted) AS i
        JOIN dbo.LopHocPhan AS lhp WITH (UPDLOCK, HOLDLOCK)
            ON lhp.MaLHP = i.MaLHP
        WHERE (
            SELECT COUNT_BIG(*)
            FROM dbo.DangKy AS dk WITH (UPDLOCK, HOLDLOCK)
            WHERE dk.MaLHP = lhp.MaLHP
        ) > lhp.SiSoToiDa
    )
        THROW 50001, N'Số đăng ký vượt sĩ số tối đa của lớp học phần.', 1;
END;
GO

CREATE TRIGGER dbo.TR_LopHocPhan_KiemTraSiSo
ON dbo.LopHocPhan
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(SiSoToiDa) RETURN;
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE (
            SELECT COUNT_BIG(*)
            FROM dbo.DangKy AS dk WITH (UPDLOCK, HOLDLOCK)
            WHERE dk.MaLHP = i.MaLHP
        ) > i.SiSoToiDa
    )
        THROW 50002, N'Sĩ số tối đa không thể nhỏ hơn số lượt đã đăng ký.', 1;
END;
GO
