//
//  MainViewModel.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 25.10.20.
//

import Foundation

import SwiftUI

final class MainViewModel: ObservableObject {
    
    private(set) var connectivityProvider: ConnectivityProvider
    @Published var currTurn: Turn{
        willSet {
            // This is the generic state change fire that needs to be added.
            self.objectWillChange.send()
        }
    }
    @Published var players = [Int : Player]()
    @Published var currPlayer: Int = -1 {
        willSet {
            // This is the generic state change fire that needs to be added.
            self.objectWillChange.send()
        }
        didSet {
            let player =  players[currPlayer]
            if player != nil{
                print(player!)
                self.userImage = player!.uiImage
            } else {
                self.userImage = UIImage(systemName: "person.fill")!
                self.connectivityProvider.queryPictures()
            }
        }
    }
    @Published var beforeScore: Int=5 {
        willSet {
            // This is the generic state change fire that needs to be added.
            self.objectWillChange.send()
        }
        
    }
    @Published
    var userImage: UIImage = UIImage(systemName: "cloud.heavyrain.fill")!{
        willSet {
            self.objectWillChange.send()
        }
    }
    var name: String {
            get {
                let player =  players[currPlayer]
                print(currPlayer)
                
                if player != nil{
                    print(player!)
                    return player!.displayName
                } else {
                    self.connectivityProvider.queryPictures()
                }
                return "Start"
            }}
    init(connectivityProvider: ConnectivityProvider) {
        self.currTurn = Turn(bs: 12)
        self.connectivityProvider = connectivityProvider
        self.connectivityProvider.setReceiveCallback(cb: self.receiveCallback)
        self.connectivityProvider.setPlayerReceiveCallback(cb: self.receivePlayerCallback)
        self.connectivityProvider.setSyncCallback(cb: self.receiveSyncCallback)
        self.connectivityProvider.setImageCallback(cb: self.receiveImageCallback)
        self.connectivityProvider.setPlayerNameReceiveCallback(cb: self.receivePlayerNameCallback)
        self.connectivityProvider.connect()
    }
    func receiveCallback(val: Int){
        
        DispatchQueue.main.async {
            self.currTurn.objectWillChange.send()
            self.objectWillChange.send()
            self.currTurn.beforeScore = val
            self.beforeScore = val
        }
    }
   
    func receiveSyncCallback(val: [[Int]]){
        
        var thrws : [Throw] = [Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0)]
        var i: Int = 0
        for p in val {
            thrws[i] = Throw(m: Multiplicity(rawValue: p[0])!, s: p[1])
            i += 1
        }
       print("Synced")
        DispatchQueue.main.async {
            self.currTurn.objectWillChange.send()
            self.objectWillChange.send()
            self.currTurn.thrws = thrws
        }
    }
    func receiveImageCallback(data:Data, metaData: [String:Any]){
        DispatchQueue.main.async {
            self.players[metaData["id"] as! Int] = Player(id: metaData["id"] as! Int, displayName: metaData["displayName"] as! String, uiImage: UIImage(data: data) ?? (UIImage(systemName:  "cloud.heavyrain.fill")!))
        }
    }
    func receivePlayerNameCallback(id:Int, name: String){
        DispatchQueue.main.async {
            self.players[id] = Player(id: id,displayName:  name,  uiImage: UIImage(systemName:  "person.fill")!)
        }
    }
    func receivePlayerCallback(val: Int){
        
        DispatchQueue.main.async {
            self.objectWillChange.send()
            self.currPlayer = val
            self.currTurn.thrws = [Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0),Throw(m: Multiplicity.DOUBLE, s: 0)]
        }
    }
    func sendPoints() {
        var thrws:[[Int]] = []
        for  p in  currTurn.thrws {
            thrws.append([p.section,p.multiplicity.rawValue])
        }
        let message = ["score":thrws,"mode":[[1]]]
        print(message)
        connectivityProvider.send(message: message)
    }
    func syncPoints() {
        var thrws:[[Int]] = []
        for  p in  currTurn.thrws {
            thrws.append([p.section,p.multiplicity.rawValue])
        }
        let message = ["score":thrws,"mode":[[0]]]
        print(message)
        connectivityProvider.send(message: message)
    }
}
