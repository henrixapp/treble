//
//  PointSelectView.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 21.10.20.
//

import SwiftUI
struct NumberView: View {
    var number: Int
    var color: Color = .blue
    var callback: (Int)->()
    var body: some View {
        ZStack{
            Text("\(number)").font(.footnote).fontWeight(.semibold).multilineTextAlignment(.center).background(Circle().foregroundColor( color).frame(width:20,alignment: .center)).onTapGesture(perform: {
                callback(number)
            })
        }
    }
}
struct PointSelectView: View {
    @State var scrollAmount = 1.0
    var callback: (Throw,Int)->()
    @Environment(\.presentationMode) var mode: Binding<PresentationMode>
    var i: Int
    var values : [Int] =  [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20]
    func pos (i: Int) -> CGPoint{
        return CGPoint(x:90+65*sin(CGFloat(i)/10.0*CGFloat.pi),y:90+65*cos(CGFloat(i)/10.0*CGFloat.pi))
    }
    private var points: [Int] {
            self.values.enumerated().map { Int($1) }
        }
    var body: some View {
        
        ZStack(alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/){
            ForEach(values, id: \.self) {
                if($0==Int(scrollAmount)){
                    NumberView(number:$0,color: .orange,callback: {(id)-> Void in scrollAmount=Double(id)}).position(pos(i: $0))
                }else {
                    NumberView(number: $0,callback: {(id)-> Void in scrollAmount=Double(id)}).position(pos(i: $0))
                }
                }
            
            Circle().frame(width: 36, height:36, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/).position(x:18,y:18).foregroundColor(.red).onTapGesture(count: /*@START_MENU_TOKEN@*/1/*@END_MENU_TOKEN@*/, perform: {
                let thrw = Throw(m: .single, s: 0)
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
            })
            Text("0").position(x:18,y:18)
            Circle().frame(width: 36, height:36, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/).position(x:180-18,y:18).foregroundColor(/*@START_MENU_TOKEN@*/.green/*@END_MENU_TOKEN@*/).onTapGesture(count: /*@START_MENU_TOKEN@*/1/*@END_MENU_TOKEN@*/, perform: {
                let thrw = Throw(m: .single, s: Int(scrollAmount))
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
                
            })
            Text("\(Int(scrollAmount))").position(x:180-18,y:18)
            Circle().frame(width: 36, height:36, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/).position(x:180-18,y:180-18).foregroundColor(/*@START_MENU_TOKEN@*/.green/*@END_MENU_TOKEN@*/).onTapGesture(count: /*@START_MENU_TOKEN@*/1/*@END_MENU_TOKEN@*/, perform: {
                let thrw = Throw(m: .double, s: Int(scrollAmount))
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
            })
            Text("\(Int(scrollAmount))D").position(x:180-18,y:180-18)
            Circle().frame(width: 36, height:36, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/).position(x:18,y:180-18).foregroundColor(/*@START_MENU_TOKEN@*/.green/*@END_MENU_TOKEN@*/).onTapGesture(count: /*@START_MENU_TOKEN@*/1/*@END_MENU_TOKEN@*/, perform: {
                let thrw = Throw(m: .triple, s: Int(scrollAmount))
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
            })
            Text("\(Int(scrollAmount))T").position(x:18,y:180-18)
            HStack {
                Text("25").background(Circle().frame(width:36,height: 36).foregroundColor(.green)).onTapGesture(count: /*@START_MENU_TOKEN@*/1/*@END_MENU_TOKEN@*/, perform: {
                let thrw = Throw(m: .single, s: 25)
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
            }).frame(width:36,height: 36)
                Text("50").background(Circle().frame(width:36,height:36).foregroundColor(.red)).onTapGesture(count: 1, perform: {
                let thrw = Throw(m: .double, s: 25)
                callback(thrw,i)
                self.mode.wrappedValue.dismiss()
            }).frame(width:36,height: 36)
            }
        }
        .frame(width: 180.0, height: 180.0).background(ZStack(alignment:.center){
                Circle().frame(width:160,alignment: .topLeading)
                Circle().frame(width: 100.0, height: 100.0,alignment: .center).foregroundColor(.blue).position(x:90,y:90)
        }).padding(.top, 18.0).focusable().digitalCrownRotation($scrollAmount, from: 1, through: 21, by: 1, sensitivity: .medium, isContinuous: true, isHapticFeedbackEnabled: /*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/).gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { value in
                    let old = scrollAmount
                    for i in values{
                        let dif = CGPoint(x:value.location.x-pos(i: i).x,y:value.location.y-pos(i: i).y)
                        if sqrt(dif.x*dif.x+dif.y*dif.y)<16 {
                            scrollAmount = Double(i)
                        }
                    }
                    if old != scrollAmount{
                        WKInterfaceDevice.current().play(.success)
                    }
                }
                .onEnded { value in
                    let old = scrollAmount
                    for i in values{
                        let dif = CGPoint(x:value.location.x-pos(i: i).x,y:value.location.y-pos(i: i).y)
                        if sqrt(dif.x*dif.x+dif.y*dif.y)<16 {
                            scrollAmount = Double(i)
                        }
                    }
                    if old != scrollAmount{
                        WKInterfaceDevice.current().play(.click)
                    }
                }
        )
    }
}

struct PointSelectView_Previews: PreviewProvider {
    static var previews: some View {
        PointSelectView(callback: {(t: Throw,i: Int) in  }, i:1
        )
    }
}
