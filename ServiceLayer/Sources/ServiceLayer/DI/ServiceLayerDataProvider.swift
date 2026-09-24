import Foundation

public enum ServiceLayerDataProvider {
    public static let httpManager: HttpManagerProtocol = HttpManager()

    public static func mockHttpManager(responses: [HttpConstants.Path: Data]) -> HttpManagerProtocol {
        MockHttpManager(responses: responses)
    }
}
