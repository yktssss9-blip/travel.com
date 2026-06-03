// Services_GitHubTemplateService.swift
// travel.com

import Foundation

actor GitHubTemplateService {

    func fetchCountries() async throws -> CountriesResponse {
        guard let url = URL(string: APIConstants.countriesURL) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = APIConstants.fetchTimeoutSeconds
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(CountriesResponse.self, from: data)
    }

    func fetchTemplates() async throws -> TemplatesResponse {
        guard let url = URL(string: APIConstants.templatesURL) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = APIConstants.fetchTimeoutSeconds
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(TemplatesResponse.self, from: data)
    }
}
