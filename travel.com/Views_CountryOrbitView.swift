// Views_CountryOrbitView.swift
// travel.com

import SwiftUI
import Combine

struct OrbitCountry: Identifiable {
    let id: String
    let flag: String
    let nameJa: String
}

struct CountryOrbitView: View {

    let onSelect: (OrbitCountry) -> Void

    static let countries: [OrbitCountry] = [
        OrbitCountry(id: "FR", flag: "🇫🇷", nameJa: "フランス"),
        OrbitCountry(id: "IT", flag: "🇮🇹", nameJa: "イタリア"),
        OrbitCountry(id: "ES", flag: "🇪🇸", nameJa: "スペイン"),
        OrbitCountry(id: "DE", flag: "🇩🇪", nameJa: "ドイツ"),
        OrbitCountry(id: "NL", flag: "🇳🇱", nameJa: "オランダ"),
        OrbitCountry(id: "BE", flag: "🇧🇪", nameJa: "ベルギー"),
        OrbitCountry(id: "AT", flag: "🇦🇹", nameJa: "オーストリア"),
        OrbitCountry(id: "PT", flag: "🇵🇹", nameJa: "ポルトガル"),
        OrbitCountry(id: "GR", flag: "🇬🇷", nameJa: "ギリシャ"),
        OrbitCountry(id: "CZ", flag: "🇨🇿", nameJa: "チェコ"),
        OrbitCountry(id: "CH", flag: "🇨🇭", nameJa: "スイス"),
        OrbitCountry(id: "US", flag: "🇺🇸", nameJa: "アメリカ"),
        OrbitCountry(id: "GU", flag: "🇬🇺", nameJa: "グアム"),
        OrbitCountry(id: "HI", flag: "🇺🇸", nameJa: "ハワイ"),
        OrbitCountry(id: "CA", flag: "🇨🇦", nameJa: "カナダ"),
        OrbitCountry(id: "GB", flag: "🇬🇧", nameJa: "イギリス"),
        OrbitCountry(id: "AU", flag: "🇦🇺", nameJa: "オーストラリア"),
        OrbitCountry(id: "NZ", flag: "🇳🇿", nameJa: "ニュージーランド"),
        OrbitCountry(id: "KR", flag: "🇰🇷", nameJa: "韓国"),
        OrbitCountry(id: "TW", flag: "🇹🇼", nameJa: "台湾"),
        OrbitCountry(id: "HK", flag: "🇭🇰", nameJa: "香港"),
        OrbitCountry(id: "TH", flag: "🇹🇭", nameJa: "タイ"),
        OrbitCountry(id: "SG", flag: "🇸🇬", nameJa: "シンガポール"),
        OrbitCountry(id: "PH", flag: "🇵🇭", nameJa: "フィリピン"),
        OrbitCountry(id: "MY", flag: "🇲🇾", nameJa: "マレーシア"),
        OrbitCountry(id: "AE", flag: "🇦🇪", nameJa: "UAE"),
        OrbitCountry(id: "TR", flag: "🇹🇷", nameJa: "トルコ"),
        OrbitCountry(id: "MV", flag: "🇲🇻", nameJa: "モルディブ"),
        OrbitCountry(id: "MX", flag: "🇲🇽", nameJa: "メキシコ"),
        OrbitCountry(id: "VN", flag: "🇻🇳", nameJa: "ベトナム"),
        OrbitCountry(id: "ID", flag: "🇮🇩", nameJa: "インドネシア"),
        OrbitCountry(id: "EG", flag: "🇪🇬", nameJa: "エジプト"),
        OrbitCountry(id: "KH", flag: "🇰🇭", nameJa: "カンボジア"),
        OrbitCountry(id: "LK", flag: "🇱🇰", nameJa: "スリランカ"),
        OrbitCountry(id: "IN", flag: "🇮🇳", nameJa: "インド"),
        OrbitCountry(id: "CN", flag: "🇨🇳", nameJa: "中国"),
    ]

    @State private var rotationAngle: Double = 0
    @State private var dragOffset: Double = 0
    @State private var isUserInteracting: Bool = false

    private let horizontalRadius: Double = 130
    private let verticalRadius: Double = 40
    private let angleStep: Double = 10 // 360 ÷ 36

    // 50秒/周 = 360 / 50 / 60 度/フレーム
    private let degreesPerFrame: Double = 360.0 / 50.0 / 60.0

    private let rotationTimer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    private func toRadians(_ degrees: Double) -> Double {
        degrees * .pi / 180.0
    }

    var body: some View {
        ZStack {
            Text("🌍")
                .font(.system(size: 60))

            ForEach(Array(Self.countries.enumerated()), id: \.element.id) { index, country in
                let angle = angleStep * Double(index) + rotationAngle + dragOffset
                let rad = toRadians(angle)
                let x = cos(rad) * horizontalRadius
                let y = sin(rad) * verticalRadius
                let sinVal = sin(rad)
                let scale = 0.5 + 0.5 * (sinVal + 1) / 2
                let opacity = sinVal < -0.3 ? 0.0 : 0.3 + 0.7 * (sinVal + 1) / 2

                Button {
                    onSelect(country)
                } label: {
                    Text(country.flag)
                        .font(.system(size: 32))
                }
                .buttonStyle(.plain)
                .offset(x: x, y: y)
                .scaleEffect(scale)
                .opacity(opacity)
                .zIndex(sinVal)
            }
        }
        .frame(height: 200)
        .onReceive(rotationTimer) { _ in
            guard !isUserInteracting else { return }
            rotationAngle += degreesPerFrame
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    isUserInteracting = true
                    dragOffset = value.translation.width * 0.5
                }
                .onEnded { value in
                    let velocity = value.predictedEndTranslation.width * 0.3
                    // dragOffsetをrotationAngleに吸収してからvelocityを加算
                    rotationAngle += dragOffset + velocity
                    dragOffset = 0
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        isUserInteracting = false
                    }
                }
        )
    }
}

#Preview {
    CountryOrbitView { country in
        print("Selected: \(country.nameJa)")
    }
}
