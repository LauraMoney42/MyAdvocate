import Foundation

class ReportGenerator {
    static func generateMeetingPreparationReport(
        onboardingData: OnboardingData,
        answers: [QuestionAnswer]
    ) -> MeetingReport {
        let reportDate = Date()

        // Generate summary sections
        let childProfile = generateChildProfile(onboardingData: onboardingData)
        let concerns = generateConcernsSummary(onboardingData: onboardingData, answers: answers)
        let currentSupports = generateCurrentSupports(answers: answers)
        let goals = generateGoals(answers: answers)
        let recommendations = generateRecommendations(onboardingData: onboardingData, answers: answers)

        return MeetingReport(
            id: UUID(),
            createdDate: reportDate,
            childProfile: childProfile,
            concernsSummary: concerns,
            currentSupports: currentSupports,
            goals: goals,
            recommendations: recommendations,
            state: onboardingData.selectedState ?? .california
        )
    }

    private static func generateChildProfile(onboardingData: OnboardingData) -> String {
        var profile = "Child Profile:\n"

        if let ageGroup = onboardingData.ageGroup {
            profile += "• Age Group: \(ageGroup.description)\n"
        }

        if let state = onboardingData.selectedState {
            profile += "• State: \(state.fullName)\n"
        }

        if !onboardingData.primaryConcerns.isEmpty {
            let concernTitles = onboardingData.primaryConcerns.map { $0.title }.joined(separator: ", ")
            profile += "• Primary Areas of Concern: \(concernTitles)\n"
        }

        return profile
    }

    private static func generateConcernsSummary(onboardingData: OnboardingData, answers: [QuestionAnswer]) -> String {
        var summary = "Areas of Concern:\n"

        // Add primary concerns from onboarding
        for concern in onboardingData.primaryConcerns {
            summary += "• \(concern.title): \(concern.description)\n"
        }

        // Add specific concerns from questionnaire answers
        let concernAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.answer.lowercased().contains("struggle") ||
                answer.answer.lowercased().contains("difficulty") ||
                answer.answer.lowercased().contains("challenge")
            )
        }

        if !concernAnswers.isEmpty {
            summary += "\nSpecific Challenges Identified:\n"
            for answer in concernAnswers {
                summary += "• \(answer.answer)\n"
            }
        }

        return summary
    }

    private static func generateCurrentSupports(answers: [QuestionAnswer]) -> String {
        var supports = "Current Supports and Accommodations:\n"

        // Look for answers about current accommodations by content
        let supportAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.answer.lowercased().contains("accommodation") ||
                answer.answer.lowercased().contains("support") ||
                answer.answer.lowercased().contains("therapy") ||
                answer.answer.lowercased().contains("services") ||
                answer.answer.lowercased().contains("specialist")
            )
        }

        if supportAnswers.isEmpty {
            supports += "• No specific accommodations currently documented\n"
        } else {
            for answer in supportAnswers {
                supports += "• \(answer.answer)\n"
            }
        }

        return supports
    }

    private static func generateGoals(answers: [QuestionAnswer]) -> String {
        var goals = "Educational Goals:\n"

        // Look for goal-related answers by content
        let goalAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.answer.lowercased().contains("goal") ||
                answer.answer.lowercased().contains("improve") ||
                answer.answer.lowercased().contains("increase") ||
                answer.answer.lowercased().contains("better") ||
                answer.answer.lowercased().contains("development")
            )
        }

        if goalAnswers.isEmpty {
            goals += "• Improve academic performance\n"
            goals += "• Increase independence in learning\n"
            goals += "• Better classroom participation\n"
        } else {
            for answer in goalAnswers {
                goals += "• \(answer.answer)\n"
            }
        }

        return goals
    }

    private static func generateRecommendations(onboardingData: OnboardingData, answers: [QuestionAnswer]) -> String {
        var recommendations = "Recommended Discussion Points for IEP/504 Meeting:\n"

        // State-specific recommendations
        if let state = onboardingData.selectedState {
            switch state {
            case .california:
                recommendations += "• Request evaluation under California Education Code Section 56320\n"
            case .texas:
                recommendations += "• Schedule ARD (Admission, Review, and Dismissal) Committee meeting\n"
            case .newYork:
                recommendations += "• Request Committee on Special Education (CSE) review\n"
            case .arkansas:
                recommendations += "• Contact Arkansas Parent Information and Training Center\n"
            case .oklahoma:
                recommendations += "• Review Oklahoma special education regulations\n"
            }
        }

        // Age-specific recommendations
        if let ageGroup = onboardingData.ageGroup {
            switch ageGroup {
            case .preschool:
                recommendations += "• Discuss early intervention services\n"
                recommendations += "• Plan transition to kindergarten supports\n"
            case .elementary:
                recommendations += "• Focus on foundational academic skills\n"
                recommendations += "• Discuss classroom accommodations\n"
            case .middle:
                recommendations += "• Address transition to secondary education\n"
                recommendations += "• Plan for increased independence\n"
            case .high:
                recommendations += "• Develop transition plan for post-secondary goals\n"
                recommendations += "• Discuss graduation requirements\n"
            case .transition:
                recommendations += "• Focus on adult living skills\n"
                recommendations += "• Plan vocational training or employment\n"
            }
        }

        // Generic recommendations
        recommendations += "• Request specific, measurable goals\n"
        recommendations += "• Ask about progress monitoring methods\n"
        recommendations += "• Discuss communication plan with school team\n"

        return recommendations
    }
}

// MARK: - Meeting Report Model
struct MeetingReport: Identifiable, Codable {
    let id: UUID
    let createdDate: Date
    let childProfile: String
    let concernsSummary: String
    let currentSupports: String
    let goals: String
    let recommendations: String
    let state: USState

    var formattedReport: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long

        return """
        Meeting Preparation Report
        Generated: \(formatter.string(from: createdDate))

        \(childProfile)

        \(concernsSummary)

        \(currentSupports)

        \(goals)

        \(recommendations)

        Next Steps:
        • Schedule meeting with school team
        • Bring copy of this report to meeting
        • Prepare questions based on recommendations
        • Follow up on action items after meeting

        Generated by MyAdvocate - Your IEP/504 Plan Preparation Assistant
        """
    }
}

// MARK: - Unified Report Generator (Works with unified questionnaire)
class UnifiedReportGenerator {
    static func generateMeetingPreparationReport(answers: [QuestionAnswer]) -> MeetingReport {
        let reportDate = Date()

        // Extract onboarding information from first 3 questions by finding matching question IDs
        let allQuestions = QuestionLoader.loadQuestions()
        let stateQuestion = allQuestions.first { $0.text.contains("Which state do you live in") }
        let ageQuestion = allQuestions.first { $0.text.contains("What is your child's age group") }
        let concernsQuestion = allQuestions.first { $0.text.contains("What are the main areas where your child may need support") }

        let stateAnswer = answers.first { $0.questionId == stateQuestion?.id }?.answer
        let ageAnswer = answers.first { $0.questionId == ageQuestion?.id }?.answer
        let concernsAnswer = answers.first { $0.questionId == concernsQuestion?.id }?.answer

        // Parse state from answer
        let state = parseStateFromAnswer(stateAnswer)

        // Generate report sections
        let childProfile = generateUnifiedChildProfile(stateAnswer: stateAnswer, ageAnswer: ageAnswer, concernsAnswer: concernsAnswer)
        let concerns = generateUnifiedConcernsSummary(concernsAnswer: concernsAnswer, answers: answers)
        let currentSupports = generateUnifiedCurrentSupports(answers: answers)
        let goals = generateUnifiedGoals(answers: answers)
        let recommendations = generateUnifiedRecommendations(state: state, ageAnswer: ageAnswer, answers: answers)

        return MeetingReport(
            id: UUID(),
            createdDate: reportDate,
            childProfile: childProfile,
            concernsSummary: concerns,
            currentSupports: currentSupports,
            goals: goals,
            recommendations: recommendations,
            state: state
        )
    }

    private static func parseStateFromAnswer(_ stateAnswer: String?) -> USState {
        guard let answer = stateAnswer else { return .california }

        if answer.contains("Arkansas") { return .arkansas }
        if answer.contains("California") { return .california }
        if answer.contains("New York") { return .newYork }
        if answer.contains("Oklahoma") { return .oklahoma }
        if answer.contains("Texas") { return .texas }

        return .california // Default fallback
    }

    private static func generateUnifiedChildProfile(stateAnswer: String?, ageAnswer: String?, concernsAnswer: String?) -> String {
        var profile = "Child Profile:\n"

        if let ageAnswer = ageAnswer {
            profile += "• Age Group: \(ageAnswer)\n"
        }

        if let stateAnswer = stateAnswer {
            profile += "• State: \(stateAnswer)\n"
        }

        if let concernsAnswer = concernsAnswer {
            profile += "• Primary Areas of Concern: \(concernsAnswer)\n"
        }

        return profile
    }

    private static func generateUnifiedConcernsSummary(concernsAnswer: String?, answers: [QuestionAnswer]) -> String {
        var summary = "Areas of Concern:\n"

        // Add primary concerns from onboarding question
        if let concerns = concernsAnswer {
            summary += "• \(concerns)\n"
        }

        // Add specific concerns from questionnaire answers
        let concernAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.answer.lowercased().contains("struggle") ||
                answer.answer.lowercased().contains("difficulty") ||
                answer.answer.lowercased().contains("challenge") ||
                answer.answer.lowercased().contains("below grade level") ||
                answer.answer.lowercased().contains("often struggles")
            )
        }

        if !concernAnswers.isEmpty {
            summary += "\nSpecific Challenges Identified:\n"
            for answer in concernAnswers {
                summary += "• \(answer.answer)\n"
            }
        }

        return summary
    }

    private static func generateUnifiedCurrentSupports(answers: [QuestionAnswer]) -> String {
        var supports = "Current Supports and Accommodations:\n"

        // Look for answers about current accommodations, services, and professionals
        let supportAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.answer.lowercased().contains("accommodation") ||
                answer.answer.lowercased().contains("support") ||
                answer.answer.lowercased().contains("therapy") ||
                answer.answer.lowercased().contains("services") ||
                answer.answer.lowercased().contains("specialist") ||
                answer.answer.lowercased().contains("teacher") ||
                answer.answer.lowercased().contains("pathologist") ||
                answer.answer.lowercased().contains("therapist") ||
                answer.answer.lowercased().contains("psychologist")
            )
        }

        if supportAnswers.isEmpty {
            supports += "• No specific accommodations currently documented\n"
            supports += "• Ready to discuss potential support needs\n"
        } else {
            for answer in supportAnswers {
                supports += "• \(answer.answer)\n"
            }
        }

        return supports
    }

    private static func generateUnifiedGoals(answers: [QuestionAnswer]) -> String {
        var goals = "Educational Goals:\n"

        // Find questions by content for more reliable matching
        let allQuestions = QuestionLoader.loadQuestions()
        let educationalGoalsQuestion = allQuestions.first { $0.text.contains("What are your main goals for your child's educational support") }
        let postSecondaryGoalsQuestion = allQuestions.first { $0.text.contains("What are your child's post-secondary goals") }
        let careerInterestQuestion = allQuestions.first { $0.text.contains("What career areas interest your child") }

        // Look for goal-related answers
        let goalAnswers = answers.filter { answer in
            !answer.answer.isEmpty && (
                answer.questionId == educationalGoalsQuestion?.id ||
                answer.questionId == postSecondaryGoalsQuestion?.id ||
                answer.questionId == careerInterestQuestion?.id ||
                answer.answer.lowercased().contains("goal") ||
                answer.answer.lowercased().contains("improve") ||
                answer.answer.lowercased().contains("better") ||
                answer.answer.lowercased().contains("development")
            )
        }

        if goalAnswers.isEmpty {
            goals += "• Improve academic performance and classroom participation\n"
            goals += "• Develop age-appropriate independence skills\n"
            goals += "• Build effective learning strategies\n"
        } else {
            for answer in goalAnswers {
                goals += "• \(answer.answer)\n"
            }
        }

        return goals
    }

    private static func generateUnifiedRecommendations(state: USState, ageAnswer: String?, answers: [QuestionAnswer]) -> String {
        var recommendations = "Recommended Discussion Points for IEP/504 Meeting:\n"

        // State-specific recommendations
        switch state {
        case .california:
            recommendations += "• Request evaluation under California Education Code Section 56320\n"
        case .texas:
            recommendations += "• Schedule ARD (Admission, Review, and Dismissal) Committee meeting\n"
        case .newYork:
            recommendations += "• Request Committee on Special Education (CSE) review\n"
        case .arkansas:
            recommendations += "• Contact Arkansas Parent Information and Training Center\n"
        case .oklahoma:
            recommendations += "• Review Oklahoma special education regulations\n"
        }

        // Age-specific recommendations based on age answer
        if let ageAnswer = ageAnswer {
            if ageAnswer.contains("Preschool") {
                recommendations += "• Discuss early intervention services\n"
                recommendations += "• Plan transition to kindergarten supports\n"
            } else if ageAnswer.contains("Elementary") {
                recommendations += "• Focus on foundational academic skills\n"
                recommendations += "• Discuss classroom accommodations\n"
            } else if ageAnswer.contains("Middle") {
                recommendations += "• Address transition to secondary education\n"
                recommendations += "• Plan for increased independence\n"
            } else if ageAnswer.contains("High School") {
                recommendations += "• Develop transition plan for post-secondary goals\n"
                recommendations += "• Discuss graduation requirements\n"
            } else if ageAnswer.contains("Transition") {
                recommendations += "• Focus on adult living skills\n"
                recommendations += "• Plan vocational training or employment\n"
            }
        }

        // Specific recommendations based on answers
        let needsAssessment = answers.contains { answer in
            answer.answer.lowercased().contains("below grade level") ||
            answer.answer.lowercased().contains("often struggles") ||
            answer.answer.lowercased().contains("rarely participates")
        }

        if needsAssessment {
            recommendations += "• Request comprehensive educational evaluation\n"
            recommendations += "• Consider IEP eligibility assessment\n"
        }

        // Generic recommendations
        recommendations += "• Request specific, measurable goals\n"
        recommendations += "• Ask about progress monitoring methods\n"
        recommendations += "• Discuss communication plan with school team\n"
        recommendations += "• Bring questions about accommodations and supports\n"

        return recommendations
    }
}