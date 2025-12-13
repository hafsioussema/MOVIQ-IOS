//
//  DeveloperSettingsView.swift
//  MOVIQ
//
//  Created on November 10, 2025.
//  Developer tools for testing onboarding and app states
//

import SwiftUI

struct DeveloperSettingsView: View {
    @AppStorage("hasSeenIntroOnboarding") private var hasSeenIntroOnboarding = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Onboarding Controls")) {
                    // Intro Onboarding Status
                    HStack {
                        Text("Intro Onboarding Seen")
                        Spacer()
                        Text(hasSeenIntroOnboarding ? "Yes" : "No")
                            .foregroundColor(hasSeenIntroOnboarding ? .green : .orange)
                    }
                    
                    // Reset Intro Onboarding
                    Button(action: {
                        hasSeenIntroOnboarding = false
                        showAlertMessage("Intro onboarding reset! Restart the app to see it again.")
                    }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset Intro Onboarding")
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                Section(header: Text("Authentication")) {
                    Button(action: {
                        Task {
                            do {
                                try await AuthService.shared.logout()
                                showAlertMessage("Logged out successfully!")
                            } catch {
                                showAlertMessage("Error logging out: \(error.localizedDescription)")
                            }
                        }
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Logout")
                        }
                        .foregroundColor(.red)
                    }
                }
                
                Section(header: Text("Info")) {
                    Text("Use these tools to test different app states during development. Changes may require restarting the app.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Developer Settings")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Developer Tools", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func showAlertMessage(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}

#Preview {
    DeveloperSettingsView()
}
