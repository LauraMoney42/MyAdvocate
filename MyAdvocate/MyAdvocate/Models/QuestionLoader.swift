import Foundation

class QuestionLoader {
    static func loadQuestions() -> [Question] {
        print("DEBUG: loadQuestions() called")
        guard let url = Bundle.main.url(forResource: "sample_questions", withExtension: "json") else {
            print("ERROR: Could not find sample_questions.json file")
            return generateFallbackQuestions()
        }
        print("DEBUG: Found JSON file at: \(url.path)")

        do {
            let data = try Data(contentsOf: url)
            print("DEBUG: Loaded JSON data, size: \(data.count) bytes")

            // First try to decode as raw JSON to see if it's valid
            if let jsonObject = try? JSONSerialization.jsonObject(with: data) {
                print("DEBUG: JSON is valid - contains \(type(of: jsonObject))")
                if let dict = jsonObject as? [String: Any], let questions = dict["questions"] as? [[String: Any]] {
                    print("DEBUG: Found \(questions.count) questions in raw JSON")
                    // Print first question details
                    if let firstQ = questions.first {
                        print("DEBUG: First question - id: \(firstQ["id"] ?? "nil"), text: \(String(describing: firstQ["text"]))")
                    }
                } else {
                    print("ERROR: JSON structure is wrong - can't find questions array")
                }
            } else {
                print("ERROR: JSON is not valid")
            }

            print("DEBUG: About to decode QuestionData...")
            let decoder = JSONDecoder()
            let questionData = try decoder.decode(QuestionData.self, from: data)
            print("DEBUG: Successfully decoded QuestionData with \(questionData.questions.count) questions")

            // Print details of decoded questions
            for (index, question) in questionData.questions.enumerated() {
                print("DEBUG: Question \(index + 1): id=\(question.id), text=\(String(question.text.prefix(50)))...")
            }

            let sortedQuestions = questionData.questions.sorted { $0.order < $1.order }
            print("DEBUG: Returning \(sortedQuestions.count) sorted questions")
            return sortedQuestions
        } catch let DecodingError.dataCorrupted(context) {
            print("ERROR: Data corrupted - \(context.debugDescription)")
            print("ERROR: Coding path: \(context.codingPath)")
            return generateFallbackQuestions()
        } catch let DecodingError.keyNotFound(key, context) {
            print("ERROR: Key '\(key)' not found - \(context.debugDescription)")
            print("ERROR: Coding path: \(context.codingPath)")
            return generateFallbackQuestions()
        } catch let DecodingError.typeMismatch(type, context) {
            print("ERROR: Type mismatch for \(type) - \(context.debugDescription)")
            print("ERROR: Coding path: \(context.codingPath)")
            return generateFallbackQuestions()
        } catch let DecodingError.valueNotFound(type, context) {
            print("ERROR: Value not found for \(type) - \(context.debugDescription)")
            print("ERROR: Coding path: \(context.codingPath)")
            return generateFallbackQuestions()
        } catch {
            print("ERROR: Unknown error loading questions from JSON: \(error)")
            print("ERROR: Error type: \(type(of: error))")
            print("ERROR: Error details: \(error.localizedDescription)")
            return generateFallbackQuestions()
        }
    }

    private static func generateFallbackQuestions() -> [Question] {
        print("DEBUG: No fallback questions - returning empty array")
        return []
    }

    static func loadQuestionsForUser(onboardingData: OnboardingData) -> [Question] {
        let allQuestions = loadQuestions()
        let stateSpecific = loadStateSpecificQuestions(for: onboardingData.selectedState)
        let combinedQuestions = allQuestions + stateSpecific

        return filterQuestionsForUser(questions: combinedQuestions, onboardingData: onboardingData)
    }

    private static func loadStateSpecificQuestions(for state: USState?) -> [Question] {
        guard let state = state,
              let url = Bundle.main.url(forResource: "sample_questions", withExtension: "json") else {
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let questionData = try JSONDecoder().decode(QuestionData.self, from: data)

            let stateKey = state.rawValue.lowercased()
            if let stateQuestions = questionData.stateSpecificQuestions[stateKey] {
                return stateQuestions
            }

            return []
        } catch {
            print("Error loading state-specific questions: \(error)")
            return []
        }
    }

    private static func filterQuestionsForUser(questions: [Question], onboardingData: OnboardingData) -> [Question] {
        return questions
            .filter { question in
                // Filter by age group
                guard let ageGroup = onboardingData.ageGroup else { return false }
                guard question.ageGroups.contains(ageGroup) else { return false }

                // Filter by concerns
                let userConcerns = onboardingData.primaryConcerns
                let questionConcerns = Set(question.concerns)
                return !userConcerns.isDisjoint(with: questionConcerns) || question.concerns.isEmpty
            }
            .sorted { $0.order < $1.order }
    }
}

// MARK: - JSON Data Structures
struct QuestionData: Codable {
    let questions: [Question]
    let stateSpecificQuestions: [String: [Question]]
}


