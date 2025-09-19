import Foundation

// MARK: - Question Types
enum QuestionType: String, Codable {
    case multipleChoice = "multipleChoice"
    case singleChoice = "singleChoice"
    case text = "text"
    case scale = "scale"
    case yesNo = "yesNo"
}

// MARK: - Question Model
struct Question: Identifiable, Codable {
    let id: String
    let text: String
    let type: QuestionType
    let options: [String]? // For choice questions
    let category: QuestionCategory
    let ageGroups: [AgeGroup] // Which age groups this question applies to
    let concerns: [ConcernCategory] // Which concerns this question relates to
    let isRequired: Bool
    let skipLogic: SkipLogic?

    // For display order
    let order: Int

    init(id: String, text: String, type: QuestionType, options: [String]? = nil, category: QuestionCategory, ageGroups: [AgeGroup], concerns: [ConcernCategory], isRequired: Bool, skipLogic: SkipLogic? = nil, order: Int) {
        self.id = id
        self.text = text
        self.type = type
        self.options = options
        self.category = category
        self.ageGroups = ageGroups
        self.concerns = concerns
        self.isRequired = isRequired
        self.skipLogic = skipLogic
        self.order = order
    }
}

// MARK: - Question Categories
enum QuestionCategory: String, Codable, CaseIterable {
    case academic = "academic"
    case behavioral = "behavioral"
    case social = "social"
    case physical = "physical"
    case communication = "communication"
    case current_supports = "current_supports"
    case family_situation = "family_situation"
    case goals = "goals"

    var displayName: String {
        switch self {
        case .academic:
            return "Academic Performance"
        case .behavioral:
            return "Behavioral Considerations"
        case .social:
            return "Social & Emotional"
        case .physical:
            return "Physical & Medical"
        case .communication:
            return "Communication"
        case .current_supports:
            return "Current Support"
        case .family_situation:
            return "Family & School Context"
        case .goals:
            return "Goals & Expectations"
        }
    }
}

// MARK: - Skip Logic
struct SkipLogic: Codable {
    let triggerAnswer: String
    let skipToQuestionId: String?
    let skipToCategory: QuestionCategory?
    let endQuestionnaire: Bool

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        triggerAnswer = try container.decode(String.self, forKey: .triggerAnswer)
        skipToQuestionId = try container.decodeIfPresent(String.self, forKey: .skipToQuestionId)
        skipToCategory = try container.decodeIfPresent(QuestionCategory.self, forKey: .skipToCategory)
        endQuestionnaire = try container.decodeIfPresent(Bool.self, forKey: .endQuestionnaire) ?? false
    }

    private enum CodingKeys: String, CodingKey {
        case triggerAnswer, skipToQuestionId, skipToCategory, endQuestionnaire
    }
}

// MARK: - Answer Model
struct QuestionAnswer: Identifiable, Codable {
    let id: UUID
    let questionId: String
    let answer: String
    let timestamp: Date

    init(id: UUID = UUID(), questionId: String, answer: String, timestamp: Date = Date()) {
        self.id = id
        self.questionId = questionId
        self.answer = answer
        self.timestamp = timestamp
    }
}

// MARK: - Questionnaire Session
class QuestionnaireSession: ObservableObject {
    @Published var currentQuestionIndex: Int = 0
    @Published var answers: [QuestionAnswer] = []
    @Published var isCompleted: Bool = false
    @Published var filteredQuestions: [Question] = []

    private let onboardingData: OnboardingData
    private let allQuestions: [Question]

    init(onboardingData: OnboardingData) {
        self.onboardingData = onboardingData
        self.allQuestions = QuestionLoader.loadQuestions()
        self.filteredQuestions = QuestionLoader.loadQuestionsForUser(onboardingData: onboardingData)
    }

    var currentQuestion: Question? {
        guard currentQuestionIndex < filteredQuestions.count else { return nil }
        return filteredQuestions[currentQuestionIndex]
    }

    var progress: Double {
        guard !filteredQuestions.isEmpty else { return 0.0 }
        return Double(currentQuestionIndex + 1) / Double(filteredQuestions.count)
    }

    func answerCurrentQuestion(_ answer: String) {
        guard let question = currentQuestion else { return }

        let questionAnswer = QuestionAnswer(questionId: question.id, answer: answer)
        answers.append(questionAnswer)

        // Check for skip logic
        if let skipLogic = question.skipLogic, skipLogic.triggerAnswer == answer {
            handleSkipLogic(skipLogic)
        } else {
            moveToNextQuestion()
        }
    }

    private func moveToNextQuestion() {
        if currentQuestionIndex < filteredQuestions.count - 1 {
            currentQuestionIndex += 1
        } else {
            isCompleted = true
        }
    }

    private func handleSkipLogic(_ skipLogic: SkipLogic) {
        if skipLogic.endQuestionnaire {
            isCompleted = true
            return
        }

        if let skipToCategory = skipLogic.skipToCategory {
            // Find first question in the target category
            if let targetIndex = filteredQuestions.firstIndex(where: { $0.category == skipToCategory }) {
                currentQuestionIndex = targetIndex
            } else {
                moveToNextQuestion()
            }
        } else {
            moveToNextQuestion()
        }
    }

}

// MARK: - Unified Questionnaire Session (No Onboarding Required)
class UnifiedQuestionnaireSession: ObservableObject {
    @Published var currentQuestionIndex: Int = 0
    @Published var answers: [QuestionAnswer] = []
    @Published var isCompleted: Bool = false
    @Published var allQuestions: [Question] = []

    init() {
        print("DEBUG: UnifiedQuestionnaireSession init() starting...")
        self.allQuestions = QuestionLoader.loadQuestions()
        print("DEBUG: UnifiedQuestionnaireSession loaded \(allQuestions.count) questions")

        if allQuestions.isEmpty {
            print("ERROR: NO QUESTIONS LOADED! This is the problem.")
            // Force a test load
            print("DEBUG: Testing basic JSON parsing...")
            if let url = Bundle.main.url(forResource: "sample_questions", withExtension: "json") {
                print("DEBUG: JSON file exists at: \(url.path)")
                if let data = try? Data(contentsOf: url) {
                    print("DEBUG: JSON data size: \(data.count) bytes")
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        print("DEBUG: JSON parses correctly, keys: \(Array(json.keys))")
                        if let questions = json["questions"] as? [[String: Any]] {
                            print("DEBUG: Questions array has \(questions.count) items")
                        }
                    }
                }
            }
        }

        for (index, question) in allQuestions.enumerated() {
            print("DEBUG: Question \(index + 1): \(question.text)")
        }
    }

    var currentQuestion: Question? {
        guard currentQuestionIndex < allQuestions.count else { return nil }
        return allQuestions[currentQuestionIndex]
    }

    var progress: Double {
        guard !allQuestions.isEmpty else { return 0.0 }
        return Double(currentQuestionIndex + 1) / Double(allQuestions.count)
    }

    func answerCurrentQuestion(_ answer: String) {
        guard let question = currentQuestion else { return }

        // Remove any previous answer for this question
        answers.removeAll { $0.questionId == question.id }

        // Add new answer (only if not empty)
        if !answer.isEmpty {
            let questionAnswer = QuestionAnswer(questionId: question.id, answer: answer)
            answers.append(questionAnswer)
        }

        moveToNextQuestion()
    }

    func goToPreviousQuestion() {
        if currentQuestionIndex > 0 {
            currentQuestionIndex -= 1
        }
    }

    private func moveToNextQuestion() {
        if currentQuestionIndex < allQuestions.count - 1 {
            currentQuestionIndex += 1
        } else {
            isCompleted = true
        }
    }
}

