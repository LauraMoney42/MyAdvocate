import SwiftUI

struct OnboardingContainerView: View {
    @State private var currentStep: OnboardingStep = .welcome
    @State private var onboardingData = OnboardingData()

    var body: some View {
        NavigationView {
            VStack {
                // Progress Indicator
                if currentStep != .welcome && currentStep != .completed {
                    ProgressView(value: progressValue, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle())
                        .padding(.horizontal)
                        .padding(.top, 8)
                }

                // Current Step Content
                switch currentStep {
                case .welcome:
                    WelcomeView(currentStep: $currentStep)
                case .privacy:
                    PrivacyView(currentStep: $currentStep)
                case .stateSelection:
                    StateSelectionView(
                        currentStep: $currentStep,
                        onboardingData: $onboardingData
                    )
                case .ageGroup:
                    AgeGroupView(
                        currentStep: $currentStep,
                        onboardingData: $onboardingData
                    )
                case .primaryConcern:
                    PrimaryConcernView(
                        currentStep: $currentStep,
                        onboardingData: $onboardingData
                    )
                case .completed:
                    OnboardingCompletedView(onboardingData: onboardingData)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }

    private var progressValue: Double {
        switch currentStep {
        case .welcome, .completed:
            return 0.0
        case .privacy:
            return 0.2
        case .stateSelection:
            return 0.4
        case .ageGroup:
            return 0.6
        case .primaryConcern:
            return 0.8
        }
    }
}

// MARK: - State Selection View
struct StateSelectionView: View {
    @Binding var currentStep: OnboardingStep
    @Binding var onboardingData: OnboardingData
    @State private var selectedState: USState?

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header Section
                VStack(spacing: 12) {
                    Text("Select Your State")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text("MyAdvocate provides state-specific information about IEP and 504 plan requirements in your area.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top, 32)
                .padding(.bottom, 24)

                // State Selection List - Responsive height
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(USState.allCases, id: \.self) { state in
                            StateListItem(
                                state: state,
                                isSelected: selectedState == state
                            ) {
                                selectedState = state
                                onboardingData.selectedState = state
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .frame(maxHeight: max(200, geometry.size.height - 280)) // Responsive max height
                .layoutPriority(1)

                Spacer(minLength: 16)

                // Continue Button Section - Fixed at bottom
                VStack(spacing: 16) {
                    Button(action: {
                        if selectedState != nil {
                            currentStep = .ageGroup
                        }
                    }) {
                        HStack {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(.white)

                            if selectedState != nil {
                                Image(systemName: "arrow.right")
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(selectedState != nil ? Color.blue : Color.gray)
                        .cornerRadius(12)
                    }
                    .disabled(selectedState == nil)
                    .animation(.easeInOut(duration: 0.2), value: selectedState)

                    // Back Button
                    Button("Back") {
                        currentStep = .privacy
                    }
                    .font(.body)
                    .foregroundColor(.blue)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .navigationBarHidden(true)
    }
}

// MARK: - State List Item Component
struct StateListItem: View {
    let state: USState
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // State abbreviation in a circle
                Text(state.rawValue)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(isSelected ? .white : .blue)
                    .frame(width: 50, height: 50)
                    .background(isSelected ? Color.blue : Color(.systemGray6))
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(isSelected ? Color.blue : Color(.systemGray4), lineWidth: 2)
                    )

                // State full name
                VStack(alignment: .leading, spacing: 4) {
                    Text(state.fullName)
                        .font(.headline)
                        .foregroundColor(isSelected ? .white : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text("Tap to select \(state.fullName)")
                        .font(.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                        .font(.title2)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel("\(state.fullName)")
        .accessibilityHint("Select \(state.fullName) as your state")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Age Group Selection View
struct AgeGroupView: View {
    @Binding var currentStep: OnboardingStep
    @Binding var onboardingData: OnboardingData
    @State private var selectedAgeGroup: AgeGroup?

    var body: some View {
        VStack(spacing: 24) {
            // Header Section
            VStack(spacing: 12) {
                Text("Child's Age Group")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("This helps us provide age-appropriate accommodations and resources for your child's educational needs.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top, 32)

            // Age Group Selection
            VStack(spacing: 12) {
                ForEach(AgeGroup.allCases, id: \.self) { ageGroup in
                    AgeGroupCard(
                        ageGroup: ageGroup,
                        isSelected: selectedAgeGroup == ageGroup
                    ) {
                        selectedAgeGroup = ageGroup
                        onboardingData.ageGroup = ageGroup
                    }
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            // Navigation Buttons
            VStack(spacing: 16) {
                Button(action: {
                    if selectedAgeGroup != nil {
                        currentStep = .primaryConcern
                    }
                }) {
                    HStack {
                        Text("Continue")
                            .font(.headline)
                            .foregroundColor(.white)

                        if selectedAgeGroup != nil {
                            Image(systemName: "arrow.right")
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(selectedAgeGroup != nil ? Color.blue : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(selectedAgeGroup == nil)
                .animation(.easeInOut(duration: 0.2), value: selectedAgeGroup)

                // Back Button
                Button("Back") {
                    currentStep = .stateSelection
                }
                .font(.body)
                .foregroundColor(.blue)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Age Group Card Component
struct AgeGroupCard: View {
    let ageGroup: AgeGroup
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(ageGroup.description)
                        .font(.headline)
                        .foregroundColor(isSelected ? .white : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(educationalContext)
                        .font(.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                        .font(.title2)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel(ageGroup.description)
        .accessibilityHint("Select \(ageGroup.description)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var educationalContext: String {
        switch ageGroup {
        case .preschool:
            return "Early intervention and preschool services"
        case .elementary:
            return "Elementary school accommodations"
        case .middle:
            return "Middle school transition support"
        case .high:
            return "High school and graduation planning"
        case .transition:
            return "Post-secondary transition services"
        }
    }
}

// MARK: - Primary Concern Selection View
struct PrimaryConcernView: View {
    @Binding var currentStep: OnboardingStep
    @Binding var onboardingData: OnboardingData
    @State private var selectedConcerns: Set<ConcernCategory> = []

    var body: some View {
        VStack(spacing: 24) {
            // Header Section
            VStack(spacing: 12) {
                Text("Areas of Concern")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Select all areas where your child may need support. You can choose multiple areas.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.top, 32)

            // Concern Categories Selection
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(ConcernCategory.allCases, id: \.self) { concern in
                        ConcernCard(
                            concern: concern,
                            isSelected: selectedConcerns.contains(concern)
                        ) {
                            toggleConcern(concern)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            // Selection Count
            if !selectedConcerns.isEmpty {
                Text("\(selectedConcerns.count) area\(selectedConcerns.count == 1 ? "" : "s") selected")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .animation(.easeInOut(duration: 0.2), value: selectedConcerns.count)
            }

            // Navigation Buttons
            VStack(spacing: 16) {
                Button(action: {
                    if !selectedConcerns.isEmpty {
                        currentStep = .completed
                    }
                }) {
                    HStack {
                        Text("Complete Setup")
                            .font(.headline)
                            .foregroundColor(.white)

                        if !selectedConcerns.isEmpty {
                            Image(systemName: "checkmark")
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(!selectedConcerns.isEmpty ? Color.blue : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(selectedConcerns.isEmpty)
                .animation(.easeInOut(duration: 0.2), value: selectedConcerns.isEmpty)

                // Back Button
                Button("Back") {
                    currentStep = .ageGroup
                }
                .font(.body)
                .foregroundColor(.blue)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .navigationBarHidden(true)
        .onAppear {
            selectedConcerns = onboardingData.primaryConcerns
        }
    }

    private func toggleConcern(_ concern: ConcernCategory) {
        if selectedConcerns.contains(concern) {
            selectedConcerns.remove(concern)
        } else {
            selectedConcerns.insert(concern)
        }
        onboardingData.primaryConcerns = selectedConcerns
    }
}

// MARK: - Concern Card Component
struct ConcernCard: View {
    let concern: ConcernCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                // Icon based on concern type
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : .blue)

                Text(concern.title)
                    .font(.headline)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)

                Text(concern.description)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 120)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel(concern.title)
        .accessibilityHint(concern.description)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var iconName: String {
        switch concern {
        case .learning:
            return "book.fill"
        case .behavior:
            return "person.crop.circle.badge.exclamationmark"
        case .attention:
            return "eye.fill"
        case .communication:
            return "bubble.left.and.bubble.right.fill"
        case .physical:
            return "figure.walk"
        case .social:
            return "heart.fill"
        case .multiple:
            return "square.grid.2x2.fill"
        case .unsure:
            return "questionmark.circle.fill"
        }
    }
}

// MARK: - Onboarding Completed View
struct OnboardingCompletedView: View {
    let onboardingData: OnboardingData
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("shouldLaunchQuestionnaireDirectly") private var shouldLaunchQuestionnaireDirectly = false

    var body: some View {
        VStack(spacing: 32) {
            // Success Icon
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.green)

                Text("Setup Complete!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 64)

            // Summary
            VStack(spacing: 16) {
                Text("You're ready to prepare for your child's IEP or 504 plan meeting.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Configuration Summary
                VStack(spacing: 12) {
                    if let state = onboardingData.selectedState {
                        SummaryRow(icon: "location.fill", title: "State", value: state.fullName)
                    }

                    if let ageGroup = onboardingData.ageGroup {
                        SummaryRow(icon: "person.fill", title: "Age Group", value: ageGroup.description)
                    }

                    if !onboardingData.primaryConcerns.isEmpty {
                        SummaryRow(
                            icon: "heart.fill",
                            title: "Areas of Focus",
                            value: "\(onboardingData.primaryConcerns.count) selected"
                        )
                    }
                }
                .padding(.horizontal, 20)
            }

            Spacer()

            // Start Button
            Button(action: {
                // Save onboarding completion and flag to launch questionnaire directly
                hasCompletedOnboarding = true
                shouldLaunchQuestionnaireDirectly = true

                // Save onboarding data for the questionnaire
                saveOnboardingData()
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
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .navigationBarHidden(true)
    }

    private func saveOnboardingData() {
        // Save onboarding data to UserDefaults for the questionnaire
        if let encodedData = try? JSONEncoder().encode(onboardingData) {
            UserDefaults.standard.set(encodedData, forKey: "savedOnboardingData")
        }
    }
}

// MARK: - Summary Row Component
struct SummaryRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)

            Text(title)
                .font(.body)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.body)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    OnboardingContainerView()
}