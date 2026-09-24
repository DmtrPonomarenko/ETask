import Foundation

public enum ServiceLayerDataProvider {
    public static let httpManager: HttpManagerProtocol = HttpManager()
}
