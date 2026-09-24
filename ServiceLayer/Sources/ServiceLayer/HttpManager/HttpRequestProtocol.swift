public protocol HttpRequestProtocol {
    var path: HttpConstants.Path { get }
    var method: HttpConstants.Method { get }
}

public enum HttpConstants {
    public enum Path: String, Sendable {
        case balance = "/balance"
        case transactions = "/transactions"
    }

    public enum Method: String {
        case get = "GET"
        case post = "POST"
    }
}

enum HttpError: Error {
    case somethingWentWrong
}
