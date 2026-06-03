// Constants_APIConstants.swift
// travel.com

import Foundation

enum APIConstants {
    /// GitHub Raw JSON ベースURL（実運用時はリポジトリのRaw URLに変更してください）
    nonisolated(unsafe) static let githubRawBaseURL = "https://raw.githubusercontent.com/your-username/travel-com-data/main/data"

    nonisolated(unsafe) static let countriesURL = "\(githubRawBaseURL)/countries.json"
    nonisolated(unsafe) static let templatesURL = "\(githubRawBaseURL)/templates.json"

    /// ネットワークタイムアウト秒数
    nonisolated(unsafe) static let fetchTimeoutSeconds: Double = 5.0
}

enum BundleConstants {
    static let countriesFileName = "countries"
    static let templatesFileName = "templates"
}
