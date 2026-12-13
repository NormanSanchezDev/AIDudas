//
//  AIDudasApp.swift
//  AIDudas
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI
import SwiftData

@main
struct AIDudasApp: App {

    var body: some Scene {
        WindowGroup {
            ChatView()
                .aiTheme()
        }
    }
}
