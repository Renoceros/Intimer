//
//  IntervalModel.swift
//  Intimer
//
//  Created by Moreno Kristovan on 20/04/26.
//
import Foundation

struct IntervalModel: Identifiable {
    let id = UUID()
    var time: [Int]
    var title: String
    var label: [String]
    var sound: String
    var isOnSound: Bool
    var haptics: String
    var isOnHaptics: Bool
    var isInfinite: Bool
    var cycle: Int
}
