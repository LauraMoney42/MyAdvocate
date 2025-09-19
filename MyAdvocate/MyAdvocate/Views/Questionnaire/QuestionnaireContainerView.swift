import SwiftUI

// MARK: - Unified Questionnaire View (No Onboarding Required)
struct UnifiedQuestionnaireView: View {
    @StateObject private var session: UnifiedQuestionnaireSession
    @State private var currentAnswer: String = ""
    @Environment(\.dismiss) private var dismiss
    let onCompletion: ((MeetingReport) -> Void)?

    init(onCompletion: ((MeetingReport) -> Void)? = nil) {
        self._session = StateObject(wrappedValue: UnifiedQuestionnaireSession())
        self.onCompletion = onCompletion
    }

    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Progress Header
                    progressHeader

                    // Question Content
                    if session.isCompleted {
                        questionnaireCompletedView
                    } else if let currentQuestion = session.currentQuestion {
                        questionContent(currentQuestion, geometry: geometry)
                    } else {
                        emptyStateView
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack) // Ensures consistent behavior on iPad
        .onAppear {
            loadSavedAnswer()
        }
    }

    // MARK: - Progress Header
    private var progressHeader: some View {
        VStack(spacing: 12) {
            // Progress Bar
            HStack {
                Button("Exit") {
                    dismiss()
                }
                .font(.body)
                .foregroundColor(.blue)

                Spacer()

                Text("Question \(session.currentQuestionIndex + 1) of \(session.allQuestions.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Progress Indicator
            ProgressView(value: session.progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
    }

    // MARK: - Question Content
    private func questionContent(_ question: Question, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Question View
            ScrollView {
                QuestionView(
                    question: question,
                    answer: $currentAnswer,
                    onAnswerSelected: { answer in
                        currentAnswer = answer
                        session.answerCurrentQuestion(answer)
                    }
                )
                .frame(minHeight: geometry.size.height * 0.6)
            }

            Spacer()

            // Navigation Buttons
            navigationButtons
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(.systemBackground))
        }
    }

    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        VStack(spacing: 12) {
            // Next/Continue Button
            Button(action: {
                if !currentAnswer.isEmpty {
                    session.answerCurrentQuestion(currentAnswer)
                    currentAnswer = ""
                    loadSavedAnswer()
                }
            }) {
                HStack {
                    Text(session.currentQuestionIndex == session.allQuestions.count - 1 ? "Complete" : "Next")
                        .font(.headline)
                        .foregroundColor(.white)

                    if !currentAnswer.isEmpty {
                        Image(systemName: "arrow.right")
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(!currentAnswer.isEmpty ? Color.blue : Color.gray)
                .cornerRadius(12)
            }
            .disabled(currentAnswer.isEmpty)
            .animation(.easeInOut(duration: 0.2), value: currentAnswer.isEmpty)

            // Back Button
            if session.currentQuestionIndex > 0 {
                Button("Previous Question") {
                    session.goToPreviousQuestion()
                    loadSavedAnswer()
                }
                .font(.body)
                .foregroundColor(.blue)
            }

            // Skip Button (for non-required questions)
            if let currentQuestion = session.currentQuestion, !currentQuestion.isRequired {
                Button("Skip This Question") {
                    session.answerCurrentQuestion("")
                    currentAnswer = ""
                    loadSavedAnswer()
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Questionnaire Completed View
    private var questionnaireCompletedView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Success Icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)

            VStack(spacing: 16) {
                Text("Questionnaire Complete!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("You've provided valuable information about your child's needs. Your personalized meeting preparation document is ready.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            // Action Buttons
            VStack(spacing: 16) {
                Button(action: {
                    // Generate report using questionnaire answers
                    let report = UnifiedReportGenerator.generateMeetingPreparationReport(
                        answers: session.answers
                    )
                    onCompletion?(report)
                }) {
                    HStack {
                        Text("Generate My Report")
                            .font(.headline)
                            .foregroundColor(.white)

                        Image(systemName: "doc.text")
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
                }

                Button(action: {
                    dismiss()
                }) {
                    Text("Return to Main Menu")
                        .font(.body)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "questionmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                Text("No Questions Available")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("There was an issue loading the questionnaire. Please try again later.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            Button("Go Back") {
                dismiss()
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.blue)
            .cornerRadius(12)
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Helper Methods
    private func loadSavedAnswer() {
        guard let currentQuestion = session.currentQuestion else {
            currentAnswer = ""
            return
        }

        // Load existing answer if available
        if let existingAnswer = session.answers.first(where: { $0.questionId == currentQuestion.id }) {
            currentAnswer = existingAnswer.answer
        } else {
            currentAnswer = ""
        }
    }
}

// MARK: - Original QuestionnaireContainerView (Maintaining for compatibility)
struct QuestionnaireContainerView: View {
    let onboardingData: OnboardingData
    @StateObject private var session: QuestionnaireSession
    @State private var currentAnswer: String = ""
    @Environment(\.dismiss) private var dismiss
    let onCompletion: ((MeetingReport) -> Void)?

    init(onboardingData: OnboardingData, onCompletion: ((MeetingReport) -> Void)? = nil) {
        self.onboardingData = onboardingData
        self._session = StateObject(wrappedValue: QuestionnaireSession(onboardingData: onboardingData))
        self.onCompletion = onCompletion
    }

    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    // Progress Header
                    progressHeader

                    // Question Content
                    if session.isCompleted {
                        questionnaireCompletedView
                    } else if let currentQuestion = session.currentQuestion {
                        questionContent(currentQuestion, geometry: geometry)
                    } else {
                        emptyStateView
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack) // Ensures consistent behavior on iPad
        .onAppear {
            loadSavedAnswer()
        }
    }

    // MARK: - Progress Header
    private var progressHeader: some View {
        VStack(spacing: 12) {
            // Progress Bar
            HStack {
                Button("Exit") {
                    dismiss()
                }
                .font(.body)
                .foregroundColor(.blue)

                Spacer()

                Text("Question \(session.currentQuestionIndex + 1) of \(session.filteredQuestions.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Progress Indicator
            ProgressView(value: session.progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
    }

    // MARK: - Question Content
    private func questionContent(_ question: Question, geometry: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Question View
            ScrollView {
                QuestionView(
                    question: question,
                    answer: $currentAnswer,
                    onAnswerSelected: { answer in
                        currentAnswer = answer
                        session.answerCurrentQuestion(answer)
                    }
                )
                .frame(minHeight: geometry.size.height * 0.6)
            }

            Spacer()

            // Navigation Buttons
            navigationButtons
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(.systemBackground))
        }
    }

    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        VStack(spacing: 12) {
            // Next/Continue Button
            Button(action: {
                if !currentAnswer.isEmpty {
                    session.answerCurrentQuestion(currentAnswer)
                    currentAnswer = ""
                    loadSavedAnswer()
                }
            }) {
                HStack {
                    Text(session.currentQuestionIndex == session.filteredQuestions.count - 1 ? "Complete" : "Next")
                        .font(.headline)
                        .foregroundColor(.white)

                    if !currentAnswer.isEmpty {
                        Image(systemName: "arrow.right")
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(!currentAnswer.isEmpty ? Color.blue : Color.gray)
                .cornerRadius(12)
            }
            .disabled(currentAnswer.isEmpty)
            .animation(.easeInOut(duration: 0.2), value: currentAnswer.isEmpty)

            // Back Button
            if session.currentQuestionIndex > 0 {
                Button("Previous Question") {
                    session.goToPreviousQuestion()
                    loadSavedAnswer()
                }
                .font(.body)
                .foregroundColor(.blue)
            }

            // Skip Button (for non-required questions)
            if let currentQuestion = session.currentQuestion, !currentQuestion.isRequired {
                Button("Skip This Question") {
                    session.answerCurrentQuestion("")
                    currentAnswer = ""
                    loadSavedAnswer()
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Questionnaire Completed View
    private var questionnaireCompletedView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Success Icon
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)

            VStack(spacing: 16) {
                Text("Questionnaire Complete!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("You've provided valuable information about your child's needs. Your personalized meeting preparation document is ready.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            // Action Buttons
            VStack(spacing: 16) {
                Button(action: {
                    // Generate report and navigate to Reports tab
                    let report = ReportGenerator.generateMeetingPreparationReport(
                        onboardingData: onboardingData,
                        answers: session.answers
                    )
                    onCompletion?(report)
                }) {
                    HStack {
                        Text("Generate My Report")
                            .font(.headline)
                            .foregroundColor(.white)

                        Image(systemName: "doc.text")
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
                }

                Button(action: {
                    dismiss()
                }) {
                    Text("Return to Main Menu")
                        .font(.body)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "questionmark.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            VStack(spacing: 12) {
                Text("No Questions Available")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("There are no questions configured for your selections. Please try adjusting your preferences.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            Button("Go Back") {
                dismiss()
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.blue)
            .cornerRadius(12)
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Helper Methods
    private func loadSavedAnswer() {
        guard let currentQuestion = session.currentQuestion else {
            currentAnswer = ""
            return
        }

        // Load existing answer if available
        if let existingAnswer = session.answers.first(where: { $0.questionId == currentQuestion.id }) {
            currentAnswer = existingAnswer.answer
        } else {
            currentAnswer = ""
        }
    }
}

// MARK: - QuestionnaireSession Extension
extension QuestionnaireSession {
    func goToPreviousQuestion() {
        if currentQuestionIndex > 0 {
            currentQuestionIndex -= 1
        }
    }
}

// MARK: - Sample Questions for Testing
struct SampleQuestions {
    static func generateSampleQuestions() -> [Question] {
        return [
            Question(
                id: "sample1",
                text: "How would you describe your child's current reading level compared to their grade level?",
                type: .singleChoice,
                options: ["Well above grade level", "Above grade level", "At grade level", "Below grade level", "Well below grade level"],
                category: .academic,
                ageGroups: [.elementary, .middle, .high],
                concerns: [.learning],
                isRequired: true,
                order: 1
            ),
            Question(
                id: "sample2",
                text: "Which subjects does your child struggle with most? (Select all that apply)",
                type: .multipleChoice,
                options: ["Reading", "Writing", "Math", "Science", "Social Studies", "Foreign Language"],
                category: .academic,
                ageGroups: [.elementary, .middle, .high],
                concerns: [.learning],
                isRequired: false,
                order: 2
            ),
            Question(
                id: "sample3",
                text: "Does your child have difficulty staying focused during class?",
                type: .yesNo,
                category: .behavioral,
                ageGroups: [.preschool, .elementary, .middle, .high],
                concerns: [.attention, .behavior],
                isRequired: true,
                order: 3
            ),
            Question(
                id: "sample4",
                text: "On a scale of 1-5, how often does your child complete homework independently?",
                type: .scale,
                category: .academic,
                ageGroups: [.elementary, .middle, .high],
                concerns: [.learning, .attention],
                isRequired: false,
                order: 4
            ),
            Question(
                id: "sample5",
                text: "Please describe any specific accommodations your child currently receives:",
                type: .text,
                category: .current_supports,
                ageGroups: [.preschool, .elementary, .middle, .high, .transition],
                concerns: [.learning, .behavior, .attention, .communication, .physical, .social],
                isRequired: false,
                order: 5
            ),
            Question(
                id: "sample6",
                text: "How well does your child interact with peers during group activities?",
                type: .singleChoice,
                options: ["Very well", "Well", "Sometimes struggles", "Often struggles", "Rarely participates"],
                category: .social,
                ageGroups: [.preschool, .elementary, .middle, .high],
                concerns: [.social, .communication, .behavior],
                isRequired: true,
                order: 6
            ),
            Question(
                id: "sample7",
                text: "Does your child have any diagnosed medical conditions that affect their learning?",
                type: .yesNo,
                category: .physical,
                ageGroups: [.preschool, .elementary, .middle, .high, .transition],
                concerns: [.physical, .learning],
                isRequired: true,
                order: 7
            ),
            Question(
                id: "sample8",
                text: "What are your main goals for your child's educational support? (Select all that apply)",
                type: .multipleChoice,
                options: [
                    "Improve academic performance",
                    "Better classroom behavior",
                    "Increased independence",
                    "Better social skills",
                    "Preparation for transitions",
                    "Access to general education curriculum"
                ],
                category: .goals,
                ageGroups: [.preschool, .elementary, .middle, .high, .transition],
                concerns: [.learning, .behavior, .attention, .communication, .physical, .social],
                isRequired: true,
                order: 8
            )
        ]
    }
}

#Preview {
    let sampleOnboardingData = OnboardingData(
        selectedState: .california,
        ageGroup: .elementary,
        primaryConcerns: [.learning, .attention],
        hasCompletedOnboarding: true
    )

    QuestionnaireContainerView(onboardingData: sampleOnboardingData)
}