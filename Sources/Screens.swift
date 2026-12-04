import SwiftUI
import PhotosUI

func layNhanNgay(_ date: Date) -> String {
    let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy"
    let s = f.string(from: date), cal = Calendar.current
    if cal.isDateInToday(date) { return "Hôm nay (\(s))" }
    if cal.isDateInYesterday(date) { return "Hôm qua (\(s))" }
    if let homKia = cal.date(byAdding: .day, value: -2, to: Date()), cal.isDate(date, inSameDayAs: homKia) { return "Hôm kia (\(s))" }
    return "Ngày \(s)"
}

func locTheoKy(ngayStr: String, cheDo: String, moc: Date) -> Bool {
    if cheDo == "TAT_CA" { return true }
    let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy"
    guard let ngayPhan = ngayStr.split(separator: " ").first, let d = f.date(from: String(ngayPhan)) else { return true }
    let cal = Calendar.current
    switch cheDo {
    case "NGAY": return cal.isDate(d, inSameDayAs: moc)
    case "TUAN": return cal.isDate(d, equalTo: moc, toGranularity: .weekOfYear)
    case "THANG": return cal.isDate(d, equalTo: moc, toGranularity: .month)
    case "NAM": return cal.isDate(d, equalTo: moc, toGranularity: .year)
    default: return true
    }
}

struct ThuChiView: View {
    @EnvironmentObject var store: AppStore
    @State private var cheDo = "NGAY"; @State private var moc = Date(); @State private var timKiem = ""
    @State private var hienThem = false; @State private var loai = "CHI"; @State private var danhMuc = ""; @State private var soTien = ""; @State private var ghiChu = ""
    @State private var anhChon: PhotosPickerItem?; @State private var anhBase64 = ""; @State private var anhXemBase64 = ""

    var dsLoc: [GiaoDich] {
        store.dsThuChi.filter { gd in
            locTheoKy(ngayStr: gd.ngay, cheDo: cheDo, moc: moc) &&
            (timKiem.isEmpty || gd.danhMuc.localizedCaseInsensitiveContains(timKiem) || gd.ghiChu.localizedCaseInsensitiveContains(timKiem))
        }
    }
    var tongThu: Double { dsLoc.filter { $0.loai == "THU" }.reduce(0) { $0 + $1.soTien } }
    var tongChi: Double { dsLoc.filter { $0.loai == "CHI" }.reduce(0) { $0 + $1.soTien } }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 8) {
                Picker("", selection: $cheDo) { Text("Ngày").tag("NGAY"); Text("Tuần").tag("TUAN"); Text("Tháng").tag("THANG"); Text("Năm").tag("NAM"); Text("Tất cả").tag("TAT_CA") }.pickerStyle(.segmented).padding(.horizontal)
                if cheDo != "TAT_CA" {
                    HStack {
                        Button { doiMoc(-1) } label: { Image(systemName: "chevron.left").padding(8) }
                        Spacer()
                        Text(tieuDeMoc()).font(.subheadline.bold()).foregroundColor(Color(red: 0.48, green: 0.89, blue: 0.71))
                        Spacer()
                        Button { doiMoc(1) } label: { Image(systemName: "chevron.right").padding(8) }
                    }.padding(.horizontal)
                }
                TextField("🔍 Tìm danh mục, ghi chú...", text: $timKiem).textFieldStyle(.roundedBorder).padding(.horizontal)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Chênh lệch Thu - Chi").font(.caption).foregroundColor(.white.opacity(0.85))
                    Text(formatTien(tongThu - tongChi)).font(.title2.bold()).foregroundColor(Color(red: 0.54, green: 0.97, blue: 0.78))
                    HStack { Text("Thu: +\(formatTien(tongThu))").font(.caption.bold()).foregroundColor(.green); Spacer(); Text("Chi: -\(formatTien(tongChi))").font(.caption.bold()).foregroundColor(.red) }
                }.padding().background(Color(red: 0.0, green: 0.32, blue: 0.22)).cornerRadius(14).padding(.horizontal)
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(dsLoc) { gd in
                            HStack {
                                if !gd.anhBase64.isEmpty, let data = Data(base64Encoded: gd.anhBase64), let ui = UIImage(data: data) {
                                    Image(uiImage: ui).resizable().scaledToFill().frame(width: 44, height: 44).cornerRadius(8).onTapGesture { anhXemBase64 = gd.anhBase64 }
                                }
                                VStack(alignment: .leading) { Text(gd.danhMuc).font(.headline).foregroundColor(store.mauChu); if !gd.ghiChu.isEmpty { Text(gd.ghiChu).font(.caption).foregroundColor(.gray) }; Text(gd.ngay).font(.caption2).foregroundColor(.gray) }
                                Spacer()
                                Text("\(gd.loai == "THU" ? "+" : "-")\(formatTien(gd.soTien))").font(.subheadline.bold()).foregroundColor(gd.loai == "THU" ? .green : .red)
                                Button { store.dsThuChi.removeAll { $0.id == gd.id } } label: { Image(systemName: "trash").foregroundColor(.gray) }
                            }.padding(12).background(store.mauThe).cornerRadius(12)
                        }
                    }.padding(.horizontal).padding(.bottom, 70)
                }
            }
            Button { danhMuc = ""; soTien = ""; ghiChu = ""; anhBase64 = ""; hienThem = true } label: { Image(systemName: "plus").font(.title2.bold()).foregroundColor(.white).padding(18).background(Color(red: 0.0, green: 0.42, blue: 0.30)).clipShape(Circle()) }.padding()
        }
        .sheet(isPresented: $hienThem) {
            NavigationView {
                Form {
                    Picker("Loại", selection: $loai) { Text("➖ Chi").tag("CHI"); Text("➕ Thu").tag("THU") }.pickerStyle(.segmented)
                    TextField("Nội dung / Danh mục", text: $danhMuc); TextField("Số tiền (VNĐ)", text: $soTien).keyboardType(.numberPad); TextField("Ghi chú", text: $ghiChu)
                    PhotosPicker(selection: $anhChon, matching: .images) { Label(anhBase64.isEmpty ? "🖼️ Đính kèm ảnh hóa đơn" : "✅ Đã chọn ảnh", systemImage: "photo") }
                        .onChange(of: anhChon) { item in Task { if let d = try? await item?.loadTransferable(type: Data.self), let ui = UIImage(data: d), let jpg = ui.jpegData(compressionQuality: 0.5) { anhBase64 = jpg.base64EncodedString() } } }
                }.navigationTitle("Thêm giao dịch")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Hủy") { hienThem = false } }
                    ToolbarItem(placement: .confirmationAction) { Button("Lưu") { if let t = Double(soTien), !danhMuc.isEmpty, t > 0 { let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy HH:mm"; store.dsThuChi.insert(GiaoDich(id: Int64(Date().timeIntervalSince1970 * 1000), loai: loai, danhMuc: danhMuc, soTien: t, ghiChu: ghiChu, ngay: f.string(from: Date()), anhBase64: anhBase64), at: 0); hienThem = false } } }
                }
            }
        }
        .sheet(isPresented: Binding(get: { !anhXemBase64.isEmpty }, set: { if !$0 { anhXemBase64 = "" } })) {
            if let data = Data(base64Encoded: anhXemBase64), let ui = UIImage(data: data) { ZoomImageView(image: ui) }
        }
    }
    func doiMoc(_ val: Int) { let comp: Calendar.Component = cheDo == "NGAY" ? .day : (cheDo == "TUAN" ? .weekOfYear : (cheDo == "THANG" ? .month : .year)); if let m = Calendar.current.date(byAdding: comp, value: val, to: moc) { moc = m } }
    func tieuDeMoc() -> String { let cal = Calendar.current; switch cheDo { case "NGAY": return layNhanNgay(moc); case "TUAN": return "Tuần \(cal.component(.weekOfYear, from: moc)) - \(cal.component(.year, from: moc))"; case "THANG": return "Tháng \(cal.component(.month, from: moc))/\(cal.component(.year, from: moc))"; default: return "Năm \(cal.component(.year, from: moc))" } }
}
struct ZoomImageView: View {
    let image: UIImage; @State private var scale: CGFloat = 1.0; @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            ZStack { Color.black.ignoresSafeArea(); Image(uiImage: image).resizable().scaledToFit().scaleEffect(scale).gesture(MagnificationGesture().onChanged { scale = max(1.0, min($0, 5.0)) }) }
            .toolbar { Button("Đóng") { dismiss() } }
        }
    }
}

struct VayNoView: View {
    @EnvironmentObject var store: AppStore
    @State private var hienThem = false; @State private var loai = "CHO_VAY"; @State private var ten = ""; @State private var tien = ""; @State private var lai = ""
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(store.dsVayNo) { vn in
                        HStack {
                            VStack(alignment: .leading) { Text("\(vn.loai == "CHO_VAY" ? "Cho vay:" : "Đi vay:") \(vn.tenNguoi)").font(.headline).foregroundColor(store.mauChu).strikethrough(vn.daXong); Text("Lãi: \(vn.laiSuat, specifier: "%.1f")%/năm • \(vn.ngay)").font(.caption).foregroundColor(.gray) }
                            Spacer()
                            Text(formatTien(vn.soTien)).font(.subheadline.bold()).foregroundColor(vn.loai == "CHO_VAY" ? .green : .red)
                            Button { if let idx = store.dsVayNo.firstIndex(where: { $0.id == vn.id }) { store.dsVayNo[idx].daXong.toggle() } } label: { Image(systemName: vn.daXong ? "checkmark.circle.fill" : "circle").foregroundColor(.green) }
                            Button { store.dsVayNo.removeAll { $0.id == vn.id } } label: { Image(systemName: "trash").foregroundColor(.gray) }
                        }.padding(12).background(store.mauThe).cornerRadius(12)
                    }
                }.padding()
            }
            Button { ten = ""; tien = ""; lai = ""; hienThem = true } label: { Image(systemName: "plus").font(.title2.bold()).foregroundColor(.white).padding(18).background(Color(red: 0.0, green: 0.42, blue: 0.30)).clipShape(Circle()) }.padding()
        }
        .sheet(isPresented: $hienThem) {
            NavigationView {
                Form {
                    Picker("Loại", selection: $loai) { Text("Cho vay").tag("CHO_VAY"); Text("Đi vay").tag("DI_VAY") }.pickerStyle(.segmented)
                    TextField("Tên người", text: $ten); TextField("Số tiền", text: $tien).keyboardType(.numberPad); TextField("Lãi suất %/năm", text: $lai).keyboardType(.decimalPad)
                }.navigationTitle("Thêm Vay / Nợ").toolbar { Button("Lưu") { if let t = Double(tien), !ten.isEmpty, t > 0 { let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy"; store.dsVayNo.insert(KhoanVayNo(id: Int64(Date().timeIntervalSince1970 * 1000), loai: loai, tenNguoi: ten, soTien: t, laiSuat: Double(lai) ?? 0, ghiChu: "", ngay: f.string(from: Date())), at: 0); hienThem = false } } }
            }
        }
    }
}

struct KinhDoanhView: View {
    @EnvironmentObject var store: AppStore
    @State private var tabCon = 0; @State private var cheDo = "NGAY"; @State private var moc = Date()
    @State private var hienThemHang = false; @State private var tenH = ""; @State private var giaN = ""; @State private var giaB = ""; @State private var sl = ""
    var lsLoc: [GiaoDichKD] { store.dsLichSuKD.filter { locTheoKy(ngayStr: $0.ngay, cheDo: cheDo, moc: moc) } }
    var body: some View {
        VStack(spacing: 10) {
            HStack { Button("+ Hàng mới") { tenH = ""; giaN = ""; giaB = ""; sl = ""; hienThemHang = true }.buttonStyle(.borderedProminent).tint(Color(red: 0.0, green: 0.42, blue: 0.30)) }.padding(.horizontal)
            Picker("", selection: $tabCon) { Text("Kho hàng (\(store.dsHang.count))").tag(0); Text("Sổ xuất/nhập (\(store.dsLichSuKD.count))").tag(1) }.pickerStyle(.segmented).padding(.horizontal)
            if tabCon == 0 {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(store.dsHang) { h in
                            HStack {
                                VStack(alignment: .leading) { Text(h.tenHang).font(.headline).foregroundColor(store.mauChu); Text("Tồn: \(h.soLuong) • Nhập: \(formatTien(h.giaNhap)) • Bán: \(formatTien(h.giaBan))").font(.caption).foregroundColor(.gray) }
                                Spacer()
                                Button("Bán 1") { if h.soLuong > 0, let i = store.dsHang.firstIndex(where: { $0.id == h.id }) { store.dsHang[i].soLuong -= 1; let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy HH:mm"; store.dsLichSuKD.insert(GiaoDichKD(id: Int64(Date().timeIntervalSince1970 * 1000), loai: "BAN_HANG", tieuDe: "Bán 1 \(h.tenHang)", soTien: h.giaBan, loiNhuan: h.giaBan - h.giaNhap, ngay: f.string(from: Date())), at: 0) } }.buttonStyle(.bordered)
                            }.padding(12).background(store.mauThe).cornerRadius(12)
                        }
                    }.padding(.horizontal)
                }
            } else {
                Picker("", selection: $cheDo) { Text("Ngày").tag("NGAY"); Text("Tuần").tag("TUAN"); Text("Tháng").tag("THANG"); Text("Năm").tag("NAM"); Text("Tất cả").tag("TAT_CA") }.pickerStyle(.segmented).padding(.horizontal)
                HStack {
                    VStack { Text("Bán hàng").font(.caption2).foregroundColor(.gray); Text(formatTien(lsLoc.filter { $0.loai == "BAN_HANG" }.reduce(0) { $0 + $1.soTien })).font(.caption.bold()).foregroundColor(.green) }
                    Spacer()
                    VStack { Text("Chi nhập").font(.caption2).foregroundColor(.gray); Text(formatTien(lsLoc.filter { $0.loai == "NHAP_HANG" }.reduce(0) { $0 + $1.soTien })).font(.caption.bold()).foregroundColor(.red) }
                    Spacer()
                    VStack { Text("Lợi nhuận").font(.caption2).foregroundColor(.gray); Text(formatTien(lsLoc.reduce(0) { $0 + $1.loiNhuan })).font(.caption.bold()).foregroundColor(Color(red: 0.48, green: 0.89, blue: 0.71)) }
                }.padding().background(store.mauThe).cornerRadius(12).padding(.horizontal)
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(lsLoc) { gd in
                            HStack { VStack(alignment: .leading) { Text(gd.tieuDe).font(.subheadline.bold()).foregroundColor(store.mauChu); Text(gd.ngay).font(.caption2).foregroundColor(.gray) }; Spacer(); Text(formatTien(gd.soTien)).font(.subheadline.bold()).foregroundColor(.green) }.padding(12).background(store.mauThe).cornerRadius(12)
                        }
                    }.padding(.horizontal)
                }
            }
        }
        .sheet(isPresented: $hienThemHang) {
            NavigationView {
                Form { TextField("Tên mặt hàng", text: $tenH); TextField("Giá nhập 1 cái", text: $giaN).keyboardType(.numberPad); TextField("Giá bán 1 cái", text: $giaB).keyboardType(.numberPad); TextField("Số lượng nhập", text: $sl).keyboardType(.numberPad) }
                .navigationTitle("Thêm mặt hàng").toolbar { Button("Lưu") { if let gn = Double(giaN), let gb = Double(giaB), let q = Int(sl), !tenH.isEmpty { let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy HH:mm"; store.dsHang.insert(MatHangKD(id: Int64(Date().timeIntervalSince1970 * 1000), tenHang: tenH, giaNhap: gn, giaBan: gb, soLuong: q), at: 0); store.dsLichSuKD.insert(GiaoDichKD(id: Int64(Date().timeIntervalSince1970 * 1000) + 1, loai: "NHAP_HANG", tieuDe: "Nhập \(q) \(tenH)", soTien: gn * Double(q), loiNhuan: 0, ngay: f.string(from: Date())), at: 0); hienThemHang = false } } }
            }
        }
    }
}

struct BaoCaoView: View {
    @EnvironmentObject var store: AppStore
    var tongThu: Double { store.dsThuChi.filter { $0.loai == "THU" }.reduce(0) { $0 + $1.soTien } }
    var tongChi: Double { store.dsThuChi.filter { $0.loai == "CHI" }.reduce(0) { $0 + $1.soTien } }
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) { Text("📊 Tỷ lệ Thu - Chi cá nhân").font(.headline).foregroundColor(store.mauChu); HStack { Text("Thu: \(formatTien(tongThu))").foregroundColor(.green); Spacer(); Text("Chi: \(formatTien(tongChi))").foregroundColor(.red) }.font(.subheadline.bold()) }.padding().background(store.mauThe).cornerRadius(14)
                VStack(alignment: .leading, spacing: 8) { Text("📈 Tổng kết Lợi nhuận Kinh doanh").font(.headline).foregroundColor(store.mauChu); Text("Lợi nhuận ròng: \(formatTien(store.dsLichSuKD.reduce(0) { $0 + $1.loiNhuan }))").foregroundColor(Color(red: 0.48, green: 0.89, blue: 0.71)).font(.title3.bold()) }.frame(maxWidth: .infinity, alignment: .leading).padding().background(store.mauThe).cornerRadius(14)
            }.padding()
        }
    }
}
