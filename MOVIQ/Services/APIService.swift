import Foundation

enum APIError: Error {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    case httpError(Int)
}

class APIService {
    static let shared = APIService()
<<<<<<< HEAD
    let baseURL = "http://localhost:3000" // Remplacez par l'URL de votre API NestJS
=======
    let baseURL = AppConfig.baseURL
    
    // Configure URLSession with custom timeout
    private let session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 60.0 // 60 seconds
        configuration.timeoutIntervalForResource = 120.0 // 120 seconds for resource
        return URLSession(configuration: configuration)
    }()
>>>>>>> origin/main
    
    private init() {}
    
    func makeRequest<T: Codable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        headers: [String: String]? = nil
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let headers = headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }

        // If Authorization header not explicitly provided, attach access token from AuthService (if any)
        if request.value(forHTTPHeaderField: "Authorization") == nil {
            if let token = AuthService.shared.getToken() {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
        }

        if let body = body {
            request.httpBody = body
        }

        // Retry logic for transient network errors (e.g., server restarting)
        let maxAttempts = 3
        var attempt = 0
        var lastNetworkError: Error?

        while attempt < maxAttempts {
            attempt += 1
            do {
<<<<<<< HEAD
                let (data, response) = try await URLSession.shared.data(for: request)
=======
                let (data, response) = try await session.data(for: request)
>>>>>>> origin/main

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw APIError.networkError(NSError(domain: "", code: -1))
                }

                guard (200...299).contains(httpResponse.statusCode) else {
                    throw APIError.httpError(httpResponse.statusCode)
                }

                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                
<<<<<<< HEAD
=======
                // Configure decoder to ignore missing keys for custom decodable types
                if #available(iOS 13.0, *) {
                    // Use this strategy for better error handling
                }
                
>>>>>>> origin/main
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📥 API Response: \(responseString.isEmpty ? "(empty)" : responseString)")
                }

                do {
                    if data.isEmpty || String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespaces).isEmpty == true {
                        print("⚠️ Empty response body received")
                        let emptyData = "{}".data(using: .utf8) ?? data
                        return try decoder.decode(T.self, from: emptyData)
                    }
                    
                    return try decoder.decode(T.self, from: data)
<<<<<<< HEAD
                } catch let decodingError {
                    print("❌ Decoding Error: \(decodingError)")
                    print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
=======
                } catch let decodingError as DecodingError {
                    print("❌ Decoding Error: \(decodingError)")
                    print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
                    
                    // Print detailed decoding error info
                    switch decodingError {
                    case .keyNotFound(let key, let context):
                        print("🔑 Key '\(key.stringValue)' not found at path: \(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    case .typeMismatch(let type, let context):
                        print("🔴 Type mismatch for type \(type) at path: \(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    case .valueNotFound(let type, let context):
                        print("🔵 Value not found for type \(type) at path: \(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    case .dataCorrupted(let context):
                        print("🔴 Data corrupted at path: \(context.codingPath.map { $0.stringValue }.joined(separator: " -> "))")
                    @unknown default:
                        print("❓ Unknown decoding error")
                    }
                    
                    throw APIError.decodingError
                } catch {
                    print("❌ Decoding Error: \(error)")
                    print("📦 Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to parse")")
>>>>>>> origin/main
                    throw APIError.decodingError
                }
            } catch _ as DecodingError {
                // Decoding won't succeed by retrying; return immediately
                throw APIError.decodingError
            } catch {
                // For network errors, retry a few times with backoff
                lastNetworkError = error

                // If it's an HTTP error (server responded with status), don't retry
                if let apiErr = error as? APIError {
                    switch apiErr {
                    case .httpError:
                        throw apiErr
                    default:
                        break
                    }
                }

                // If underlying is URLError or connectivity issue, retry
                if attempt < maxAttempts {
                    let backoffMillis = UInt64(300 * pow(2.0, Double(attempt - 1)))
                    try? await Task.sleep(nanoseconds: backoffMillis * 1_000_000)
                    continue
                } else {
                    throw APIError.networkError(lastNetworkError ?? NSError(domain: "", code: -1))
                }
            }
        }

        // Fallback
        throw APIError.networkError(lastNetworkError ?? NSError(domain: "", code: -1))
    }
    
    // MARK: - Profile Methods
    func updateProfile(with data: [String: Any]) async throws -> Bool {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: data) else {
            throw APIError.invalidURL
        }
        
        guard let url = URL(string: baseURL + "/user/me") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Ajouter le token d'authentification
        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        request.httpBody = jsonData

<<<<<<< HEAD
        let (_, response) = try await URLSession.shared.data(for: request)
=======
        let (_, response) = try await session.data(for: request)
>>>>>>> origin/main

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError(NSError(domain: "", code: -1))
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(httpResponse.statusCode)
        }

        return true
    }
<<<<<<< HEAD
=======
    
    // MARK: - TVDB Methods
    func searchTvdb(query: String) async throws -> [TvdbMediaResult] {
        return try await makeRequest(endpoint: "/tvdb/search?q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")")
    }
    
    func getSeriesDetails(id: Int) async throws -> TvdbSeriesDetails {
        return try await makeRequest(endpoint: "/tvdb/series/\(id)/details")
    }
    
    // MARK: - Multipart Upload
    func uploadImage(endpoint: String, data: Data, filename: String) async throws -> [String: String] {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        if let token = AuthService.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"memeImage\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/png\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (responseData, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
             if let errorString = String(data: responseData, encoding: .utf8) {
                print("Upload failed: \(errorString)")
            }
            throw APIError.httpError((response as? HTTPURLResponse)?.statusCode ?? 500)
        }
        
        return try JSONDecoder().decode([String: String].self, from: responseData)
    }
>>>>>>> origin/main
}
