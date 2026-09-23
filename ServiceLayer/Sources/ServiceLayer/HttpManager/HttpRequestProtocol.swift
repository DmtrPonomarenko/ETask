//
//  File.swift
//  ServiceLayer
//
//  Created by Dmitry Ponomarenko on 23.09.2026.
//

import Foundation

public protocol HttpRequestProtocol {
    var path: HttpConstants.Path { get }
    var method: HttpConstants.Method { get }
}

public enum HttpConstants {
    public enum Path: String {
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
