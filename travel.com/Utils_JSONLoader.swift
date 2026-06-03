// Utils_JSONLoader.swift
// travel.com

import Foundation

/// JSONの取得優先順：GitHub Raw → SwiftDataキャッシュ → アプリ内バンドル
enum JSONLoader {

    // MARK: - Remote Fetch

    /// GitHub Raw JSONをfetchする（タイムアウト：5秒）
    static func fetchRemote<T: Decodable>(_ type: T.Type, urlString: String) async throws -> T {
        guard let url = URL(string: urlString) else {
            throw JSONLoaderError.invalidURL(urlString)
        }
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = APIConstants.fetchTimeoutSeconds
        let session = URLSession(configuration: config)

        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Bundle Fallback

    /// アプリ内バンドルJSONを読み込む
    static func loadBundle<T: Decodable>(_ type: T.Type, fileName: String) throws -> T {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw JSONLoaderError.bundleFileNotFound(fileName)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Error

enum JSONLoaderError: LocalizedError {
    case invalidURL(String)
    case bundleFileNotFound(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL(let url):
            return "不正なURL: \(url)"
        case .bundleFileNotFound(let name):
            return "バンドルファイルが見つかりません: \(name).json"
        }
    }
}
