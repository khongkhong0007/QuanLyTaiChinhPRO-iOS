import SwiftUI

@main
struct QuanLyTaiChinhPROApp: App {
    @StateObject private var store = AppStore()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(store)
        }
    }
}

struct HieuUngTienRoiView: View {
    let bat: Bool
    @State private var roi = false
    let icons = ["💵", "🪙", "💰", "✨"]
    var body: some View {
        if bat {
            GeometryReader { geo in
                ZStack {
                    ForEach(0..<16, id: \.self) { i in
                        Text(icons[i % 4])
                            .font(.system(size: 18))
                            .opacity(0.45)
                            .position(x: CGFloat((i * 53 + 25) % max(Int(geo.size.width), 100)), y: roi ? geo.size.height + 40 : -40)
                            .animation(.linear(duration: Double(4 + i % 4)).repeatForever(autoreverses: false).delay(Double(i) * 0.3), value: roi)
                    }
                }
                .onAppear { roi = true }
            }
            .allowsHitTesting(false)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var tabChon = 0
    @State private var daMoKhoa = false
    @State private var pinNhap = ""
    @State private var hienCaiDatGD = false
    @State private var hienCaiDatPin = false
    @State private var pinMoi = ""
    let tenTabs = ["Trang chủ", "Thu chi", "Vay nợ", "Kinh doanh", "Báo cáo"]

    var body: some View {
        ZStack {
            store.mauNen.ignoresSafeArea()
            HieuUngTienRoiView(bat: store.batTienRoi)

            if !store.maPin.isEmpty && !daMoKhoa {
                VStack(spacing: 16) {
                    Text("🔒 Nhập mã PIN mở khóa").font(.title2.bold()).foregroundColor(store.mauChu)
                    SecureField("Mã PIN", text: $pinNhap).keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(width: 200)
                    Button("Mở khóa") { if pinNhap == store.maPin { daMoKhoa = true } }.buttonStyle(.borderedProminent).tint(Color(red: 0.0, green: 0.42, blue: 0.30))
                }
            } else {
                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tenTabs[tabChon]).font(.title2.bold()).foregroundColor(store.mauChu)
                            Text("Sáng tạo bởi Hoangkylucky").font(.caption).foregroundColor(Color(red: 0.48, green: 0.89, blue: 0.71))
                        }
                        Spacer()
                        Button { hienCaiDatGD = true } label: { Image(systemName: "gearshape.fill").font(.title3).foregroundColor(store.mauChu) }.padding(.trailing, 8)
                        Button { pinMoi = store.maPin; hienCaiDatPin = true } label: { Image(systemName: "lock.fill").font(.title3).foregroundColor(store.mauChu) }
                    }
                    .padding(.horizontal).padding(.vertical, 8)

                    TabView(selection: $tabChon) {
                        TrangChuView(tabChon: $tabChon).tabItem { Label("Trang chủ", systemImage: "house.fill") }.tag(0)
                        ThuChiView().tabItem { Label("Thu chi", systemImage: "list.bullet.rectangle") }.tag(1)
                        VayNoView().tabItem { Label("Vay nợ", systemImage: "person.2.fill") }.tag(2)
                        KinhDoanhView().tabItem { Label("Kinh doanh", systemImage: "cart.fill") }.tag(3)
                        BaoCaoView().tabItem { Label("Báo cáo", systemImage: "chart.bar.fill") }.tag(4)
                    }
                    .accentColor(Color(red: 0.48, green: 0.89, blue: 0.71))
                }
            }
        }
        .sheet(isPresented: $hienCaiDatGD) {
            NavigationView {
                Form {
                    Picker("Màu nền ứng dụng", selection: $store.chuDe) {
                        Text("🌿 Dịu mắt").tag("DIU")
                        Text("🌙 Tối").tag("TOI")
                        Text("☀️ Sáng").tag("SANG")
                    }.pickerStyle(.segmented)
                    Toggle("💵 Hiệu ứng tiền rơi", isOn: $store.batTienRoi)
                }
                .navigationTitle("⚙️ Cài đặt giao diện")
                .toolbar { Button("Xong") { hienCaiDatGD = false } }
            }.presentationDetents([.medium])
        }
        .sheet(isPresented: $hienCaiDatPin) {
            NavigationView {
                Form {
                    SecureField("Nhập mã PIN mới (để trống = tắt)", text: $pinMoi).keyboardType(.numberPad)
                    Button("Lưu mã PIN") { store.maPin = pinMoi; hienCaiDatPin = false }
                }
                .navigationTitle("🔒 Bảo mật mã PIN")
                .toolbar { Button("Đóng") { hienCaiDatPin = false } }
            }.presentationDetents([.medium])
        }
    }
}

struct TrangChuView: View {
    @EnvironmentObject var store: AppStore
    @Binding var tabChon: Int

    var soDuVi: Double { store.dsThuChi.reduce(0) { $0 + ($1.loai == "THU" ? $1.soTien : -$1.soTien) } }
    var choVay: Double { store.dsVayNo.filter { $0.loai == "CHO_VAY" && !$0.daXong }.reduce(0) { $0 + $1.soTien } }
    var diVay: Double { store.dsVayNo.filter { $0.loai == "DI_VAY" && !$0.daXong }.reduce(0) { $0 + $1.soTien } }
    var tonKho: Double { store.dsHang.reduce(0) { $0 + $1.giaNhap * Double($1.soLuong) } }
    var loiNhuanKD: Double { store.dsLichSuKD.reduce(0) { $0 + $1.loiNhuan } }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("TỔNG TÀI SẢN RÒNG ƯỚC TÍNH").font(.caption.bold()).foregroundColor(Color(red: 0.54, green: 0.97, blue: 0.78))
                    Text(formatTien(soDuVi + choVay + tonKho - diVay)).font(.system(size: 28, weight: .bold)).foregroundColor(Color(red: 0.54, green: 0.97, blue: 0.78))
                    Text("(Tiền mặt + Cho vay + Hàng tồn kho - Nợ phải trả)").font(.caption2).foregroundColor(.white.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading).padding().background(Color(red: 0.0, green: 0.32, blue: 0.22)).cornerRadius(16)

                Button { tabChon = 1 } label: {
                    HStack {
                        VStack(alignment: .leading) { Text("1. Ví Thu Chi Cá Nhân").font(.headline).foregroundColor(store.mauChu); Text("Số dư hiện tại").font(.caption).foregroundColor(.gray) }
                        Spacer()
                        Text(formatTien(soDuVi)).font(.headline).foregroundColor(Color(red: 0.48, green: 0.89, blue: 0.71))
                    }.padding().background(store.mauThe).cornerRadius(14)
                }

                Button { tabChon = 2 } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("2. Sổ Vay Nợ").font(.headline).foregroundColor(store.mauChu)
                        HStack { Text("Người ta nợ mình: +\(formatTien(choVay))").font(.caption).foregroundColor(.green); Spacer(); Text("Mình nợ: -\(formatTien(diVay))").font(.caption).foregroundColor(.red) }
                    }.padding().background(store.mauThe).cornerRadius(14)
                }

                Button { tabChon = 3 } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("3. Tình Hình Kinh Doanh").font(.headline).foregroundColor(store.mauChu)
                        HStack { Text("Lợi nhuận ròng: \(formatTien(loiNhuanKD))").font(.caption).foregroundColor(.green); Spacer(); Text("Tồn kho: \(formatTien(tonKho))").font(.caption).foregroundColor(.gray) }
                    }.padding().background(store.mauThe).cornerRadius(14)
                }
            }.padding()
        }.background(Color.clear)
    }
}
