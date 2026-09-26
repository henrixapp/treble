//
//  ConnectivityProvider.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 25.10.20.
//

import Foundation
import WatchConnectivity

@available(iOS 9.3, *)
class ConnectivityProvider: NSObject, WCSessionDelegate {
    
    private let session: WCSession
    private var callback: ((Int)->())?
    private var playerCallback: ((Int)->())?
    private var syncCallback: (([[Int]])->())?
    private var imageCallback:((Data,[String:Any])->())?
    private var playerNameCallback:((Int,String)->())?
    init(session: WCSession = .default) {
        self.session = session
        super.init()
        self.session.delegate = self
        self.connect()
    }
    
    func send(message: [String:Any]) -> Void {
        
        session.sendMessage(message, replyHandler: nil) { (error) in
            print(error.localizedDescription)
            if self.playerCallback != nil{
               // self.playerCallback!(0)
            }
        }
    }
    func queryPictures() -> Void {
        print("query pics")
        self.send(message: ["mode":[[2]]])
    }
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        // code
    }
    func setReceiveCallback(cb: @escaping (Int)->()){
        self.callback = cb
    }
    func setSyncCallback(cb: @escaping ([[Int]])->()){
        self.syncCallback = cb
    }
    func setPlayerReceiveCallback(cb: @escaping (Int)->()){
        self.playerCallback = cb
    }
    func setPlayerNameReceiveCallback(cb: @escaping (Int,String)->()){
        self.playerNameCallback = cb
    }
    func setImageCallback(cb: @escaping (Data,[String:Any])->()){
        self.imageCallback = cb
    }
    func  session( _ session: WCSession, didReceive file: WCSessionFile) {
        do{
        let imageData = try Data.init(contentsOf: file.fileURL)
        let metaData = file.metadata
            if self.imageCallback != nil {
                self.imageCallback!(imageData,metaData!)
            }
        } catch {
            
        }
        
            
    }
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
    //Set the label to be the result of counter
        print("didReceive")
        print(message["param"] as! String)
        if self.callback != nil && (message["param"] as! String)=="score" {
            self.callback!(message["value"] as! Int)
        }
        if self.playerCallback != nil && (message["param"] as! String)=="player" {
            self.playerCallback!(message["value"] as! Int)
        }
        if self.syncCallback != nil && (message["param"] as! String)=="sync" {
            self.syncCallback!(message["value"] as! [[Int]])
        }
        if self.playerNameCallback != nil && (message["param"] as! String)=="name" {
            self.playerNameCallback!((message["value"] as! [Any])[0] as! Int,(message["value"] as! [Any])[1] as! String)
        }
    }
    func connect() {
           guard WCSession.isSupported() else {
               print("WCSession is not supported")
               return
           }
          
           session.activate()
    }
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        // code
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // code
    }
    #endif
}
