//
//  ContentView.swift
//  Treble Companion Extension
//
//  Created by Henrik Reinstädtler on 20.10.20.
//

import SwiftUI

struct ThrowView :View{
    var thrw: Throw
    var body: some View {
        VStack {
            if thrw.multiplicity != Multiplicity.DOUBLE || thrw.section != 0  {
                if thrw.multiplicity == .double && thrw.section == 25 {
                    Text("50").font(.title2).fontWeight(.semibold).foregroundColor(Color.gray).multilineTextAlignment(.center)
                } else {
            Text("\(thrw.section)\((thrw.multiplicity == .double ? "D":(thrw.multiplicity == .triple ? "T":"")))").font(.title2).fontWeight(.semibold).foregroundColor(Color.gray).multilineTextAlignment(.center)
                }
            } else {
                Text("--").font(.title2).fontWeight(.semibold).foregroundColor(Color.gray).multilineTextAlignment(.center)
            }
        }.frame(width: 50.0, height: 50.0).background( RoundedRectangle(cornerRadius: 16, style: .continuous).frame(width: 50, height: 50, alignment: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/))
    }
}
struct ContentView: View {
    @StateObject var viewModel: MainViewModel
    var body: some View {
        HStack(){
    if viewModel.currPlayer != -1 {
        NavigationView {
            VStack {
                HStack{
                    Image(uiImage:viewModel.userImage)
                    .resizable().aspectRatio(contentMode: .fill)
                    .frame(width: 24.0, height: 24.0, alignment: .center).clipShape(Circle())
                    Text( viewModel.name).frame(width: 60, height: 75, alignment: .leading)
                        .lineLimit(2)
            Text("\(viewModel.beforeScore)").font(.largeTitle).fontWeight(.semibold).padding()
            }
        HStack {
            ForEach(self.viewModel.currTurn.thrws.indices) { i in
               
                NavigationLink(destination: PointSelectView(scrollAmount:Double((viewModel.currTurn.thrws[i].section == 0 && viewModel.currTurn.thrws[i].multiplicity == Multiplicity.DOUBLE) ? 20 : viewModel.currTurn.thrws[i].section), callback: { [self](t: Throw, i: Int) in
                    
                    self.viewModel.objectWillChange.send()
                    self.viewModel.currTurn.thrws[i] = t
                    viewModel.syncPoints()
                    print(self.viewModel)
                }, i: i)) {
                    
                    ThrowView(thrw:viewModel.currTurn.thrws[i])
                }.navigationViewStyle(StackNavigationViewStyle())
            }
        }.padding()
            VStack{
                Button(action: {[self]() in
                    viewModel.sendPoints()
                }) {
                HStack{
                    Text(viewModel.currTurn.toString(g: .points)).font(.largeTitle).fontWeight(.semibold).padding()
                }
                Image(systemName: "plus.circle").font(.title).foregroundColor(.green)
            }
            }
        }
        }
    }else {
     Text("Game not started on iPhone")
    }
    }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(viewModel: MainViewModel(connectivityProvider: ConnectivityProvider()))
    }
}
