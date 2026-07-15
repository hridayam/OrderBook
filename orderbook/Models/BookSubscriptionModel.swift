//
//  BookSubscriptionModel.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/12/26.
//

enum WSMessageMethod: String, Encodable {
    case subscribe
    case unsubscribe
}

struct BookSubscriptionModel: Encodable {
    var method: WSMessageMethod
    fileprivate let subscription: SubscriptionModel
    
    init(method: WSMessageMethod, symbol: String, nSigFigs: Int?) {
        self.method = method
        self.subscription = .init(coin: symbol, nSigFigs: nSigFigs)
    }
}

private struct SubscriptionModel: Encodable {
    let type: String = "l2Book"
    var coin: String
    var nSigFigs: Int?
}
