import Foundation

struct AppConfig {
    /// Base URL for the API server
    /// For development: http://172.18.6.197:3000
    /// For production: update with your production server URL
    static let baseURL: String = {
        #if DEBUG
        // Development: use localhost for simulator
        // If testing on physical device, replace 'localhost' with your machine's local IP address
        return "http://192.168.1.175:3000"
        #else
        // Production: update with your production URL
        return "https://your-production-api.com"
        #endif
    }()

    /// Gemini API Configuration
    struct Gemini {
        /// API endpoint for film detection
        static let detectFilmSubjectsEndpoint = "/api/vision/gemini/detect-film-subjects"
        
        /// API endpoint for detailed film analysis
        static let analyzeFilmImageEndpoint = "/api/vision/gemini/analyze-film-image"
        
        /// API endpoint for batch detection
        static let batchDetectEndpoint = "/api/vision/gemini/batch-detect"
        
        /// Timeout for API requests (seconds)
        static let requestTimeoutSeconds: TimeInterval = 30
    }

    /// Feature Flags
    struct Features {
        /// Enable Gemini-based film detection (replaces old Face++ system)
        static let useGeminiForFilmDetection = true
        
        /// Enable detailed confidence logging
        static let enableDetailedLogging = true
    }

    /// API Keys (these should ideally come from environment or secure storage)
    struct ApiKeys {
        /// Note: Never hardcode API keys in production!
        /// This is handled server-side. Client uses server endpoints only.
        static let geminiApiKey = "" // Handled by backend
    }

    /// Image Processing
    struct ImageProcessing {
        /// JPEG compression quality (0.0-1.0)
        static let jpegCompressionQuality: CGFloat = 0.8
        
        /// Maximum image dimension for upload
        static let maxImageDimension: CGFloat = 1024
        
        /// Supported MIME types
        static let supportedMimeTypes = ["image/jpeg", "image/png"]
    }
}
