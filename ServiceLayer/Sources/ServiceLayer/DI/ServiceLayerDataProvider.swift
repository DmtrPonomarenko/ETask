//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public enum ServiceLayerDataProvider {
    public static let httpManager: HttpManagerProtocol = HttpManager()
}
