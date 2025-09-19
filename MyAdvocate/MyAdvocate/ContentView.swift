//
//  ContentView.swift
//  MyAdvocate
//
//  Created by Laura Money on 9/19/25.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasAcceptedDisclaimer") private var hasAcceptedDisclaimer = false

    var body: some View {
        Group {
            if hasAcceptedDisclaimer {
                MainAppView()
            } else {
                DisclaimerFlow()
            }
        }
    }
}

// MARK: - Disclaimer Flow (Welcome + Privacy)
struct DisclaimerFlow: View {
    @State private var currentStep: OnboardingStep = .welcome
    @AppStorage("hasAcceptedDisclaimer") private var hasAcceptedDisclaimer = false

    var body: some View {
        Group {
            switch currentStep {
            case .welcome:
                WelcomeView(currentStep: $currentStep)
            case .privacy:
                PrivacyView(currentStep: $currentStep)
            case .stateSelection:
                // After disclaimer is accepted, go to main app
                Color.clear
                    .onAppear {
                        hasAcceptedDisclaimer = true
                    }
            default:
                // Handle other cases by going to main app
                Color.clear
                    .onAppear {
                        hasAcceptedDisclaimer = true
                    }
            }
        }
    }
}

// Main app interface with unified questionnaire integration
struct MainAppView: View {
    @State private var showingQuestionnaire = false
    @State private var selectedTab = 0
    @State private var generatedReports: [MeetingReport] = []

    var body: some View {
        TabView(selection: $selectedTab) {
            PrepareView(
                showingQuestionnaire: $showingQuestionnaire,
                hasCompletedQuestionnaire: !generatedReports.isEmpty
            )
            .tabItem {
                Image(systemName: "list.clipboard")
                Text("Prepare")
            }
            .tag(0)

            ReportsView(reports: generatedReports)
                .tabItem {
                    Image(systemName: "doc.text")
                    Text("Reports")
                }
                .tag(1)

            ResourcesView()
                .tabItem {
                    Image(systemName: "book")
                    Text("Resources")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
                .tag(3)
        }
        .sheet(isPresented: $showingQuestionnaire) {
            UnifiedQuestionnaireView(
                onCompletion: { report in
                    generatedReports.append(report)
                    showingQuestionnaire = false
                    selectedTab = 1 // Switch to Reports tab
                }
            )
        }
    }
}

// MARK: - Prepare Tab View
struct PrepareView: View {
    @Binding var showingQuestionnaire: Bool
    let hasCompletedQuestionnaire: Bool

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "list.clipboard.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)

                    VStack(spacing: 8) {
                        Text("Meeting Preparation")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text("Answer questions about your child's needs to generate a personalized meeting preparation guide.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .padding(.top, 32)

                Spacer()

                // Action Buttons
                VStack(spacing: 16) {
                    if hasCompletedQuestionnaire {
                        // Completed state
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.green)

                            Text("Questionnaire Completed!")
                                .font(.headline)
                                .foregroundColor(.green)

                            Text("Your meeting preparation report has been generated and is available in the Reports tab.")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)

                        Button(action: {
                            showingQuestionnaire = true
                        }) {
                            HStack {
                                Text("Start New Questionnaire")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Image(systemName: "arrow.clockwise")
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    } else {
                        // Initial state
                        Button(action: {
                            showingQuestionnaire = true
                        }) {
                            HStack {
                                Text("Start Questionnaire")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Image(systemName: "arrow.right")
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .navigationTitle("Prepare")
            .navigationBarTitleDisplayMode(.inline)
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Reports View
struct ReportsView: View {
    let reports: [MeetingReport]

    var body: some View {
        NavigationView {
            Group {
                if reports.isEmpty {
                    // Empty state
                    VStack(spacing: 24) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)

                        VStack(spacing: 8) {
                            Text("No Reports Yet")
                                .font(.title2)
                                .fontWeight(.semibold)

                            Text("Complete the questionnaire to generate your first meeting preparation report")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        Spacer()
                    }
                    .padding(.top, 64)
                } else {
                    // Reports list
                    List(reports) { report in
                        ReportRowView(report: report)
                    }
                }
            }
            .navigationTitle("Reports")
        }
        .navigationViewStyle(.stack)
    }
}

struct ReportRowView: View {
    let report: MeetingReport
    @State private var showingFullReport = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Meeting Preparation Report")
                        .font(.headline)
                        .fontWeight(.semibold)

                    Text("Generated \(report.createdDate, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                ShareLink(item: report.formattedReport) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.blue)
                }
            }

            Text("State: \(report.state.fullName)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            showingFullReport = true
        }
        .sheet(isPresented: $showingFullReport) {
            FullReportView(report: report)
        }
    }

}

// MARK: - Full Report View
struct FullReportView: View {
    let report: MeetingReport
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Meeting Preparation Report")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Generated \(report.createdDate, style: .date)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("State: \(report.state.fullName)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 20)

                    // Report Content
                    Text(report.formattedReport)
                        .font(.body)
                        .lineSpacing(4)
                        .textSelection(.enabled)

                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Report Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: report.formattedReport) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct ResourcesView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Resources")
                    .font(.largeTitle)
                    .padding()
                Text("Educational resources and guidance will be available here")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            }
            .navigationTitle("Resources")
        }
        .navigationViewStyle(.stack)
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Settings")
                    .font(.largeTitle)
                    .padding()
                Text("Privacy controls and app preferences")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            }
            .navigationTitle("Settings")
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    ContentView()
}
