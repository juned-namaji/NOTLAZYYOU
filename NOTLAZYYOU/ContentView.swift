//
//  ContentView.swift
//  NOTLAZYYOU
//
//  Created by Juned Namaji on 30/08/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                if authViewModel.currentUser?.isProfileComplete == true {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            } else {
                AuthView()
            }
        }
        .onAppear {
            authViewModel.checkAuthState()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
