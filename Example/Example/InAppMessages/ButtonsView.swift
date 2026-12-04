//
//  ButtonsView.swift
//  Example
//
//  Created by Dmitry Erofeev on 29.03.2024.
//  Copyright © 2024 Maestra. All rights reserved.
//

import SwiftUI

struct ButtonsViewline: View {
    
    var label: String
    var action: () -> ()
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(.maestraText)
            Spacer()
            Button("Show In-App") {
                action()
            }
            .frame(width: 120)
            .frame(height: 30)
            .background(Color.maestraGreen)
            .cornerRadius(16)
            .tint(.black)
        }
    }
}

struct ButtonsView: View {
    
    var viewModel: MainViewModel
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .frame(width: 350)
                .frame(height: 110)
                .foregroundColor(.maestraView)
            VStack {
                ButtonsViewline(label: "Async operation") {
                    viewModel.showInAppWithExecuteAsyncOperation()
                }
                Divider()
                ButtonsViewline(label: "Sync operation") {
                    viewModel.showInAppWithExecuteSyncOperation()
                }
            }
            .frame(width: 310)
        }
    }
}
