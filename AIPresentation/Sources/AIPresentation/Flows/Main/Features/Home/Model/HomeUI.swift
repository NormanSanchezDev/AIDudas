//
//  HomeUI.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import SwiftUI

public struct HomeUI {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey?
    
    public init() {
        self.title = LocalizedStringKey("")
        self.subtitle = nil
    }
}
