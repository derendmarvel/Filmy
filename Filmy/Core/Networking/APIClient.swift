//
//  APIClient.swift
//  Filmy
//
//  Created by Derend Marvel Hanson Prionggo on 17/12/26.
//

import Foundation

final class APIClient {

    private let baseURL: URL
    private let accessToken: String
    private let session: URLSession

    init(
        accessToken: String,
        baseURL: URL = APIConfig.baseURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.accessToken = accessToken
        self.session = session
    }

    // Creates an APIClient using the token in the app configuration.
    static func makeDefault(
        session: URLSession = .shared
    ) throws -> APIClient {

        let token = try APIConfig.accessToken()

        return APIClient(
            accessToken: token,
            session: session
        )
    }

    func request<T: Decodable>(
        _ endpoint: APIEndpoint
    ) async throws -> T {

        // MARK: Construct URL

        let url = baseURL.appending(path: endpoint.path)

        guard var components = URLComponents(
            url: url,
            resolvingAgainstBaseURL: false
        ) else {
            throw APIError.invalidURL
        }

        components.queryItems = endpoint.queryItems.isEmpty
            ? nil
            : endpoint.queryItems

        guard let finalURL = components.url else {
            throw APIError.invalidURL
        }

        // MARK: Create Request

        var request = URLRequest(url: finalURL)

        request.httpMethod = "GET"
        request.timeoutInterval = 30

        request.setValue(
            "Bearer \(accessToken)",
            forHTTPHeaderField: "Authorization"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        // MARK: Perform Request

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(
                for: request
            )

        } catch is CancellationError {
            throw CancellationError()

        } catch let error as URLError {

            if error.code == .cancelled {
                throw CancellationError()
            }

            if error.code == .timedOut {
                throw APIError.requestTimedOut
            }

            throw APIError.networkUnavailable

        } catch {
            throw APIError.networkUnavailable
        }

        // MARK: Validate Response

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(
                statusCode: httpResponse.statusCode
            )
        }

        // MARK: Decode Response

        do {
            let decoder = JSONDecoder()

            decoder.keyDecodingStrategy = .convertFromSnakeCase

            return try decoder.decode(
                T.self,
                from: data
            )

        } catch {
            throw APIError.decodingFailed
        }
    }
}
