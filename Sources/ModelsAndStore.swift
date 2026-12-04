import SwiftUI
import Foundation

struct GiaoDich: Identifiable, Codable {
    var id: Int64
    var loai: String
    var danhMuc: String
    var soTien: Double
    var ghiChu: String
    var ngay: String
    var anhBase64: String = ""
}

struct KhoanVayNo: Identifiable, Codable {
    var id: Int64
    var loai: String
    var tenNguoi: String
    var soTien: Double
    var laiSuat: Double
    var ghiChu: String
    var ngay: String
    var daXong: Bool = false
}

struct MatHangKD: Identifiable, Codable {
    var id: Int64
    var tenHang: String
    var giaNhap: Double
    var giaBan: Double
    var soLuong: Int
}

struct GiaoDichKD: Identifiable, Codable {
    var id: Int64
    var loai: String
    var tieuDe: String
    var soTien: Double
    var loiNhuan: Double
    var ngay: String
}

class AppStore: ObservableObject {
    @Published var dsThuChi: [GiaoDich] = [] { didSet { luu(dsThuChi, key: "thu_chi") } }
    @Published var dsVayNo: [KhoanVayNo] = [] { didSet { luu(dsVayNo, key: "vay_no") } }
    @Published var dsHang: [MatHangKD] = [] { didSet { luu(dsHang, key: "hang_kd") } }
    @Published var dsLichSuKD: [GiaoDichKD] = [] { didSet { luu(dsLichSuKD, key: "ls_kd") } }
    @Published var vonKD: Double = 0 { didSet { UserDefaults.standard.set(vonKD, forKey: "von_kd") } }
    @Published var chuDe: String = "DIU" { didSet { UserDefaults.standard.set(chuDe, forKey: "chu_de") } }
    @Published var batTienRoi: Bool = true { didSet { UserDefaults.standard.set(batTienRoi, forKey: "tien_roi") } }
    @Published var maPin: String = "" { didSet { UserDefaults.standard.set(maPin, forKey: "ma_pin") } }

    init() {
        dsThuChi = doc(key: "thu_chi") ?? []
        dsVayNo = doc(key: "vay_no") ?? []
        dsHang = doc(key: "hang_kd") ?? []
        dsLichSuKD = doc(key: "ls_kd") ?? []
        vonKD = UserDefaults.standard.double(forKey: "von_kd")
        chuDe = UserDefaults.standard.string(forKey: "chu_de") ?? "DIU"
        if UserDefaults.standard.object(forKey: "tien_roi") != nil {
            batTienRoi = UserDefaults.standard.bool(forKey: "tien_roi")
        }
        maPin = UserDefaults.standard.string(forKey: "ma_pin") ?? ""
    }

    private func luu<T: Encodable>(_ val: T, key: String) {
        if let d = try? JSONEncoder().encode(val) { UserDefaults.standard.set(d, forKey: key) }
    }
    private func doc<T: Decodable>(key: String) -> T? {
        guard let d = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: d)
    }

    var mauNen: Color {
        switch chuDe {
        case "TOI": return Color(red: 0.07, green: 0.09, blue: 0.08)
        case "SANG": return Color(red: 0.92, green: 0.90, blue: 0.85)
        default: return Color(red: 0.14, green: 0.20, blue: 0.17)
        }
    }
    var mauThe: Color {
        switch chuDe {
        case "TOI": return Color(red: 0.11, green: 0.14, blue: 0.13)
        case "SANG": return Color(red: 0.96, green: 0.95, blue: 0.92)
        default: return Color(red: 0.18, green: 0.25, blue: 0.22)
        }
    }
    var mauChu: Color { chuDe == "SANG" ? Color(red: 0.11, green: 0.14, blue: 0.13) : .white }
}

func formatTien(_ v: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.groupingSeparator = "."
    return (f.string(from: NSNumber(value: Int64(v))) ?? "0") + " đ"
}
