//
//  Darts.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 24.10.20.
//

import Foundation
import SwiftUI

enum Multiplicity :Int{
    case single=1
    case double=2
    case triple=3

    static let SINGLE = Multiplicity.single
    static let DOUBLE = Multiplicity.double
    static let TRIPLE = Multiplicity.triple
}
enum GameTyp: Int {
    case points = 1
    case pointsDouble = 2
    case pointsTriple = 3
    case hits = 4
    //lastly add cricket
    case pointsHit=5
}
class Throw:  ObservableObject,Hashable {
    @Published var multiplicity: Multiplicity
    @Published var section: Int
    required init(m: Multiplicity, s: Int) {
        self.multiplicity = m
        self.section = s
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(multiplicity)
        hasher.combine(section)
    }
    static func ==(lhs: Throw, rhs: Throw) -> Bool {
        return lhs.multiplicity == rhs.multiplicity && lhs.section == rhs.section
    }
}

class Player:  ObservableObject,Hashable {
    @Published var uiImage: UIImage
    @Published var id: Int
    @Published var displayName: String
    required init(id: Int, displayName: String,uiImage: UIImage) {
        self.id = id
        self.displayName = displayName
        self.uiImage = uiImage
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(uiImage)
    }
    static func ==(lhs: Player, rhs: Player) -> Bool {
        return lhs.id == rhs.id && lhs.uiImage == rhs.uiImage
    }
}

class Turn: ObservableObject {
    @Published var thrws : [Throw] = [Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0)]
    @Published var beforeScore: Int=501 {
        didSet {
            objectWillChange.send()
        }
    }
    required init(bs: Int) {
        self.beforeScore = bs
    }
    func toString(g: GameTyp = .points,hitmap: [Int] = []) ->  String {
        switch g {
        case .points:
            var count = 0
            for t in thrws {
                
                    count += t.section*t.multiplicity.rawValue
                
            }
            let s = "\(count)"
            return s
        case .hits:
            var count = 0
            for t in thrws {
                if hitmap.contains( t.section) {
                    count += 1
                }
            }
            let s = "\(count)"
            return s
        case .pointsHit:
            var count = 0
            for t in thrws {
                if  hitmap.contains( t.section) {
                    count += t.section*t.multiplicity.rawValue
                }
            }
            let s = "\(count)"
            return s
        default:
            return "Not Implemented"
        }
    }
}
