import UIKit
import Flutter
import WatchConnectivity

@available(iOS 9.3, *)
@main
@objc class AppDelegate: FlutterAppDelegate, WCSessionDelegate, FlutterImplicitEngineDelegate {
    var methodChannel: FlutterMethodChannel?
    func sendInt(value: Int, param: String){
       let session = WCSession.default;
       if(session.isPaired && session.isReachable) {
       DispatchQueue.main.async { // Send the message asynchronously
        print("Sending counter…")
        session.sendMessage(["param":param,"value": value], replyHandler: nil)
       }
       } else {
        print("Watch not reachable…")
       }
    }
    func sendName(id: Int, username: String){
       let session = WCSession.default;
       if(session.isPaired && session.isReachable) {
       DispatchQueue.main.async { // Send the message asynchronously
        print("Sending counter…")
        session.sendMessage(["param":"name","value": [id,username]], replyHandler: nil)
       }
       } else {
        print("Watch not reachable…")
       }
    }
    func sendPicture(url: String, username: String, id:Int){
       let session = WCSession.default;
       if(session.isPaired && session.isReachable) {
       DispatchQueue.main.async { // Send the message asynchronously
        print("Sending Image…")
        if(url==""){
            session.sendMessage(["param":"username","value":username],replyHandler: nil)
        }
        else{
            print(URL(string: url)!)
        session.transferFile(URL(string: url)!, metadata: ["displayName":username,"id":id])
        }
       }
       } else {
        print("Watch not reachable…")
       }
    }
    func sendInts(value: [[Int]], param: String){
       let session = WCSession.default;
       if(session.isPaired && session.isReachable) {
       DispatchQueue.main.async { // Send the message asynchronously
        print("Sending counter…")
        session.sendMessage(["param" : param, "value" : value ], replyHandler: nil)
       }
       } else {
        print("Watch not reachable…")
       }
    }
    func sendString(value: String, param: String){
       let session = WCSession.default;
       if(session.isPaired && session.isReachable){
       DispatchQueue.main.async { // Send the message asynchronously
        print("Sending counter…")
        session.sendMessage(["param":param,"value": value], replyHandler: nil,errorHandler: { (Error) in
            print(Error)
        })
       }
       }else{
        print("Watch not reachable…")
       }
    }
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if(WCSession.isSupported()){
       let session = WCSession.default;
       session.delegate = self;
       session.activate();
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(name: "myWatchChannel", binaryMessenger: messenger)
    methodChannel = FlutterMethodChannel(name: "app.henrix.treble/score", binaryMessenger: messenger)
    channel.setMethodCallHandler({
        (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in

   if(call.method == "sendCurrentPlayerToWatch"){
   // We will call a method called "sendStringToNative" in flutter.
    self.sendInt(value: call.arguments as! Int,param:"player")
    }
        if(call.method == "sendCurrentScoreToWatch"){
        // We will call a method called "sendStringToNative" in flutter.
         self.sendInt(value: call.arguments as! Int,param:"score")
         }
    if(call.method == "syncCurrentScoreToWatch") {
      self.sendInts(value:call.arguments as! [[Int]],param:  "sync")
    }
        if(call.method == "syncCurrentImageToWatch") {
        print("sendImage")
            self.sendPicture(url: (call.arguments as! [Any])[0] as! String, username: (call.arguments as! [Any])[1] as! String, id: (call.arguments as! [Any])[2] as! Int)
        }
        if(call.method == "syncPlayerNameToWatch") {
        print("sendName")
            self.sendName( id:(call.arguments as! [Any])[0] as! Int, username:  (call.arguments as! [Any])[1] as! String)
        }
    })
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Activated")
    }
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("data")
        if((message["mode"] as! [[Int]])[0][0] == 2 ){
            methodChannel!.invokeMethod("queryPictures", arguments: nil)
        }else if((message["mode"] as! [[Int]])[0][0] == 0 ){
          methodChannel!.invokeMethod("didSync",arguments:message["score"] as! [[Int]])
        } else {
          print(message["score"] as! [[Int]])
          methodChannel!.invokeMethod("didScore",arguments:message["score"] as! [[Int]])
        }
    }
    func sessionDidBecomeInactive(_ session: WCSession) {
    }
    func sessionDidDeactivate(_ session: WCSession) {
        if(WCSession.isSupported()){
           let session = WCSession.default;
           session.delegate = self;
           session.activate();
        }
    }
}
