// Services_TemplateCacheService.swift
// travel.com

import Foundation
import SwiftData

@MainActor
class TemplateCacheService {

    private let githubService = GitHubTemplateService()

    private enum VersionKey {
        static let countries = "cachedCountriesVersion"
        static let templates = "cachedTemplatesVersion"
    }

    // 起動フロー:
    // 1. GitHubTemplateServiceでfetch
    // 2. remote.version != cached.version なら SwiftDataを更新
    // 3. fetch失敗 → SwiftDataキャッシュ使用
    // 4. キャッシュなし → Bundle JSONをJSONLoaderで読み込み
    func loadTemplates(context: ModelContext) async {
        do {
            async let remoteCountries = githubService.fetchCountries()
            async let remoteTemplates = githubService.fetchTemplates()
            let (countries, templates) = try await (remoteCountries, remoteTemplates)

            let defaults = UserDefaults.standard

            if countries.version != defaults.string(forKey: VersionKey.countries) {
                try context.delete(model: CachedCountry.self)
                for dto in countries.countries {
                    context.insert(dto.toCachedCountry())
                }
                defaults.set(countries.version, forKey: VersionKey.countries)
            }

            if templates.version != defaults.string(forKey: VersionKey.templates) {
                try context.delete(model: CachedTemplate.self)
                for dto in templates.templates {
                    if let cached = dto.toCachedTemplate() {
                        context.insert(cached)
                    }
                }
                defaults.set(templates.version, forKey: VersionKey.templates)
            }
        } catch {
            let descriptor = FetchDescriptor<CachedCountry>()
            let hasCache = ((try? context.fetch(descriptor)) ?? []).isEmpty == false
            if !hasCache {
                loadFromBundle(context: context)
            }
        }
    }

    func getCountries(context: ModelContext) -> [Country] {
        let descriptor = FetchDescriptor<CachedCountry>(
            sortBy: [SortDescriptor(\.countryNameJa)]
        )
        return ((try? context.fetch(descriptor)) ?? []).map { $0.toCountry() }
    }

    func getTemplates(context: ModelContext) -> [Template] {
        let descriptor = FetchDescriptor<CachedTemplate>(
            sortBy: [SortDescriptor(\.templateId)]
        )
        return ((try? context.fetch(descriptor)) ?? []).compactMap { $0.toTemplate() }
    }

    private func loadFromBundle(context: ModelContext) {
        if let response = try? JSONLoader.loadBundle(CountriesResponse.self, fileName: BundleConstants.countriesFileName) {
            for dto in response.countries {
                context.insert(dto.toCachedCountry())
            }
        }
        if let response = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: BundleConstants.templatesFileName) {
            for dto in response.templates {
                if let cached = dto.toCachedTemplate() {
                    context.insert(cached)
                }
            }
        }
    }
}
