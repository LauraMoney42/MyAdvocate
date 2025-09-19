import Foundation

// MARK: - Onboarding Flow State Management
enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case privacy
    case stateSelection
    case ageGroup
    case primaryConcern
    case completed

    var title: String {
        switch self {
        case .welcome:
            return "Welcome to MyAdvocate"
        case .privacy:
            return "Your Privacy Commitment"
        case .stateSelection:
            return "Select Your State"
        case .ageGroup:
            return "Child's Age Group"
        case .primaryConcern:
            return "Primary Areas of Concern"
        case .completed:
            return "Let's Get Started"
        }
    }
}

// MARK: - User State Selection
enum USState: String, CaseIterable, Codable {
    case california = "CA"
    case texas = "TX"
    case newYork = "NY"
    case arkansas = "AR"
    case oklahoma = "OK"

    var fullName: String {
        switch self {
        case .california:
            return "California"
        case .texas:
            return "Texas"
        case .newYork:
            return "New York"
        case .arkansas:
            return "Arkansas"
        case .oklahoma:
            return "Oklahoma"
        }
    }
}

// MARK: - Age Groups
enum AgeGroup: String, CaseIterable, Codable {
    case preschool = "preschool"
    case elementary = "elementary"
    case middle = "middle"
    case high = "high"
    case transition = "transition"

    var description: String {
        switch self {
        case .preschool:
            return "Preschool (3-5 years)"
        case .elementary:
            return "Elementary (6-10 years)"
        case .middle:
            return "Middle School (11-13 years)"
        case .high:
            return "High School (14-18 years)"
        case .transition:
            return "Transition Age (18-21 years)"
        }
    }
}

// MARK: - Primary Concern Categories
enum ConcernCategory: String, CaseIterable, Codable {
    case learning = "learning"
    case behavior = "behavior"
    case attention = "attention"
    case communication = "communication"
    case physical = "physical"
    case social = "social"
    case multiple = "multiple"
    case unsure = "unsure"

    var title: String {
        switch self {
        case .learning:
            return "Learning Difficulties"
        case .behavior:
            return "Behavioral Challenges"
        case .attention:
            return "Attention & Focus"
        case .communication:
            return "Communication"
        case .physical:
            return "Physical/Medical"
        case .social:
            return "Social/Emotional"
        case .multiple:
            return "Multiple Areas"
        case .unsure:
            return "Not Sure Yet"
        }
    }

    var description: String {
        switch self {
        case .learning:
            return "Reading, writing, math, or other academic subjects"
        case .behavior:
            return "Classroom behavior, following directions, impulse control"
        case .attention:
            return "Staying focused, completing tasks, hyperactivity"
        case .communication:
            return "Speech, language, expressing needs"
        case .physical:
            return "Physical disabilities, medical conditions, mobility"
        case .social:
            return "Making friends, emotional regulation, anxiety"
        case .multiple:
            return "Challenges in several different areas"
        case .unsure:
            return "Still figuring out what support is needed"
        }
    }
}

// MARK: - Onboarding Data Model
struct OnboardingData: Codable {
    var selectedState: USState?
    var ageGroup: AgeGroup?
    var primaryConcerns: Set<ConcernCategory> = []
    var hasCompletedOnboarding: Bool = false

    init(selectedState: USState? = nil, ageGroup: AgeGroup? = nil, primaryConcerns: Set<ConcernCategory> = [], hasCompletedOnboarding: Bool = false) {
        self.selectedState = selectedState
        self.ageGroup = ageGroup
        self.primaryConcerns = primaryConcerns
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }

    var isReadyForQuestionnaire: Bool {
        return selectedState != nil && ageGroup != nil && !primaryConcerns.isEmpty
    }
}