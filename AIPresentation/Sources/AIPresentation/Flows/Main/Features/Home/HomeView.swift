//
//  HomeView.swift
//  AIPresentation
//
//  Created by Norman Sánchez on 15/12/26.
//

import SwiftUI

public struct HomeView: View {
    
    @State
    private var viewModel: HomeViewModel
    
    public init(viewModel: HomeViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        
    }
    
}
