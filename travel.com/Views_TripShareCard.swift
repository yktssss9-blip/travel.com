// Views_TripShareCard.swift
// travel.com

import SwiftUI

struct TripShareCardData {
    struct Item {
        let title: String
        let completed: Bool
    }
    struct Section {
        let category: TodoCategory
        let items: [Item]
    }
    let countryName: String
    let countryFlag: String
    let departureDate: Date
    let daysUntilDeparture: Int
    let sections: [Section]
    let completedCount: Int
    let totalCount: Int
}

struct TripShareCard: View {

    let data: TripShareCardData

    private let blue = Color(red: 0.1, green: 0.35, blue: 0.85)
    private let cardWidth: CGFloat = 360
    private let innerWidth: CGFloat = 320

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日"
        return f
    }()

    var body: some View {
        VStack(spacing: 0) {
            headerView
            destinationView
            Divider()
            todosView
            footerView
        }
        .frame(width: cardWidth)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(blue.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 6)
        .padding(24)
        .background(Color(.systemGroupedBackground))
    }

    private var headerView: some View {
        HStack(spacing: 10) {
            Image(systemName: "globe")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
            Text("travel.com")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            Text("旅行チェックリスト")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(blue)
    }

    private var destinationView: some View {
        HStack(spacing: 14) {
            Text(data.countryFlag)
                .font(.system(size: 44))
            VStack(alignment: .leading, spacing: 5) {
                Text(data.countryName + "旅行")
                    .font(.system(size: 18, weight: .bold))
                HStack(spacing: 8) {
                    Text(dateFormatter.string(from: data.departureDate) + "出発")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if data.daysUntilDeparture > 0 {
                        Text("あと \(data.daysUntilDeparture)日")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(blue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(blue.opacity(0.1))
                            .clipShape(Capsule())
                    } else {
                        Text("旅行中")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.green.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }

    private var todosView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(data.sections.enumerated()), id: \.offset) { sIdx, section in
                HStack(spacing: 6) {
                    Image(systemName: section.category.systemImageName)
                        .font(.caption)
                        .foregroundStyle(blue)
                    Text(section.category.displayName)
                        .font(.caption)
                        .bold()
                        .foregroundStyle(blue)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 6)

                ForEach(Array(section.items.enumerated()), id: \.offset) { idx, item in
                    HStack(spacing: 12) {
                        Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                            .font(.subheadline)
                            .foregroundStyle(item.completed ? blue : Color(.systemGray3))
                        Text(item.title)
                            .font(.subheadline)
                            .strikethrough(item.completed, color: .secondary)
                            .foregroundStyle(item.completed ? .secondary : .primary)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)

                    if idx < section.items.count - 1 {
                        Divider()
                            .padding(.leading, 52)
                    }
                }

                if sIdx < data.sections.count - 1 {
                    Divider()
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                }
            }
        }
    }

    private var footerView: some View {
        VStack(spacing: 0) {
            Divider()
                .padding(.top, 12)

            HStack {
                Text("\(data.completedCount) / \(data.totalCount) 完了")
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(blue)
                Spacer()
                Text("\(data.totalCount > 0 ? Int(Double(data.completedCount) / Double(data.totalCount) * 100) : 0)%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.systemGray5))
                    .frame(width: innerWidth, height: 8)
                RoundedRectangle(cornerRadius: 4)
                    .fill(blue)
                    .frame(
                        width: data.totalCount > 0
                            ? innerWidth * CGFloat(data.completedCount) / CGFloat(data.totalCount)
                            : 0,
                        height: 8
                    )
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            Text("travel.com で作成")
                .font(.caption2)
                .foregroundStyle(Color(.systemGray3))
                .padding(.top, 10)
                .padding(.bottom, 16)
        }
    }
}

struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
