//
//  Word.swift
//  TargetWords
//
//  Created by 根本一久 on 2025/12/27.
//

import Foundation

struct Word: Identifiable , Codable{
    let id: Int
    let word: String
    let meaning: String
    let level: String
    var status: Int
}

