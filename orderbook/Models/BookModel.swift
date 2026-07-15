//
//  BookModel.swift
//  orderbook
//
//  Created by hridayam bakshi on 7/12/26.
//

import Foundation

struct BookModel: Decodable {
    let coin: String
    let levels: [[LevelModel]]
    let time: Int
}

struct LevelModel: Decodable {
    let px: String
    let sz: String
    let n: Int
}

