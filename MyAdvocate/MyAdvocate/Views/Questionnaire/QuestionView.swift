import SwiftUI

struct QuestionView: View {
    let question: Question
    @Binding var answer: String
    let onAnswerSelected: (String) -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Question Header
            VStack(spacing: 12) {
                Text(question.text)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                if question.isRequired {
                    Text("Required")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            }
            .padding(.top, 32)

            // Question Content
            questionContent

            Spacer(minLength: 20)
        }
        .navigationBarHidden(true)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Question: \(question.text)")
    }

    @ViewBuilder
    private var questionContent: some View {
        switch question.type {
        case .multipleChoice:
            MultipleChoiceView(
                options: question.options ?? [],
                selectedAnswers: Set(answer.components(separatedBy: ",")),
                onSelectionChanged: { selections in
                    let newAnswer = Array(selections).joined(separator: ",")
                    answer = newAnswer
                    onAnswerSelected(newAnswer)
                }
            )

        case .singleChoice:
            SingleChoiceView(
                options: question.options ?? [],
                selectedAnswer: answer,
                onAnswerSelected: { selectedAnswer in
                    answer = selectedAnswer
                    onAnswerSelected(selectedAnswer)
                }
            )

        case .yesNo:
            YesNoView(
                selectedAnswer: answer,
                onAnswerSelected: { selectedAnswer in
                    answer = selectedAnswer
                    onAnswerSelected(selectedAnswer)
                }
            )

        case .scale:
            ScaleView(
                selectedValue: Int(answer) ?? 1,
                onValueSelected: { value in
                    let stringValue = String(value)
                    answer = stringValue
                    onAnswerSelected(stringValue)
                }
            )

        case .text:
            TextInputView(
                text: $answer,
                onTextChanged: { newText in
                    // Don't auto-advance on text changes
                    // Text will be submitted when user taps Continue
                }
            )
        }
    }
}

// MARK: - Multiple Choice View
struct MultipleChoiceView: View {
    let options: [String]
    let selectedAnswers: Set<String>
    let onSelectionChanged: (Set<String>) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("Select all that apply")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.bottom, 8)

            LazyVStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    ChoiceCard(
                        text: option,
                        isSelected: selectedAnswers.contains(option),
                        isMultiSelect: true
                    ) {
                        var newSelection = selectedAnswers
                        if selectedAnswers.contains(option) {
                            newSelection.remove(option)
                        } else {
                            newSelection.insert(option)
                        }
                        onSelectionChanged(newSelection)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Single Choice View
struct SingleChoiceView: View {
    let options: [String]
    let selectedAnswer: String
    let onAnswerSelected: (String) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("Select one option")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.bottom, 8)

            LazyVStack(spacing: 12) {
                ForEach(options, id: \.self) { option in
                    ChoiceCard(
                        text: option,
                        isSelected: selectedAnswer == option,
                        isMultiSelect: false
                    ) {
                        onAnswerSelected(option)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Yes/No View
struct YesNoView: View {
    let selectedAnswer: String
    let onAnswerSelected: (String) -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Yes Button
                Button(action: {
                    onAnswerSelected("Yes")
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title2)
                        Text("Yes")
                            .font(.headline)
                    }
                    .foregroundColor(selectedAnswer == "Yes" ? .white : .primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: touchTargetHeight)
                    .background(selectedAnswer == "Yes" ? Color.green : Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedAnswer == "Yes" ? Color.green : Color.clear, lineWidth: 2)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityLabel("Yes")
                .accessibilityHint("Select yes for this question")
                .accessibilityAddTraits(selectedAnswer == "Yes" ? .isSelected : [])

                // No Button
                Button(action: {
                    onAnswerSelected("No")
                }) {
                    HStack {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                        Text("No")
                            .font(.headline)
                    }
                    .foregroundColor(selectedAnswer == "No" ? .white : .primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: touchTargetHeight)
                    .background(selectedAnswer == "No" ? Color.red : Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedAnswer == "No" ? Color.red : Color.clear, lineWidth: 2)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityLabel("No")
                .accessibilityHint("Select no for this question")
                .accessibilityAddTraits(selectedAnswer == "No" ? .isSelected : [])
            }
            .padding(.horizontal, 20)
        }
    }

    // Device-appropriate touch target sizing
    private var touchTargetHeight: CGFloat {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return 60 // iPad preferred size
        } else {
            return 50 // iPhone size
        }
        #else
        return 50
        #endif
    }
}

// MARK: - Scale View
struct ScaleView: View {
    let selectedValue: Int
    let onValueSelected: (Int) -> Void
    private let scaleRange = 1...5

    var body: some View {
        VStack(spacing: 20) {
            // Scale Labels
            HStack {
                Text("Not at all")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("Extremely")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 40)

            // Scale Buttons
            HStack(spacing: 8) {
                ForEach(scaleRange, id: \.self) { value in
                    Button(action: {
                        onValueSelected(value)
                    }) {
                        Text("\(value)")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(selectedValue == value ? .white : .primary)
                            .frame(width: touchTargetSize, height: touchTargetSize)
                            .background(selectedValue == value ? Color.blue : Color(.systemGray6))
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(selectedValue == value ? Color.blue : Color(.systemGray4), lineWidth: 2)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .accessibilityLabel("Rate \(value) out of 5")
                    .accessibilityHint("Select rating of \(value)")
                    .accessibilityAddTraits(selectedValue == value ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)

            // Current Selection
            if selectedValue > 0 {
                Text("Selected: \(selectedValue)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }

    // Device-appropriate touch target sizing
    private var touchTargetSize: CGFloat {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            return 60 // iPad preferred size
        } else {
            return 44 // iPhone minimum size
        }
        #else
        return 44
        #endif
    }
}

// MARK: - Text Input View
struct TextInputView: View {
    @Binding var text: String
    let onTextChanged: (String) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Please provide details:")
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextField("Enter your response here...", text: $text, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(3...6)
                .padding(.horizontal, 20)
                .onSubmit {
                    // Only call onTextChanged when user submits (return/done)
                    onTextChanged(text)
                }
                .accessibilityLabel("Text input field")
                .accessibilityHint("Enter your detailed response")
        }
    }
}

// MARK: - Choice Card Component
struct ChoiceCard: View {
    let text: String
    let isSelected: Bool
    let isMultiSelect: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Selection Indicator
                if isMultiSelect {
                    Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                        .font(.title2)
                        .foregroundColor(isSelected ? .blue : .secondary)
                } else {
                    Image(systemName: isSelected ? "circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isSelected ? .blue : .secondary)
                }

                // Choice Text
                Text(text)
                    .font(.body)
                    .foregroundColor(isSelected ? .blue : .primary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                // Selected Indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel(text)
        .accessibilityHint(isMultiSelect ? "Tap to toggle selection" : "Tap to select this option")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    let sampleQuestion = Question(
        id: "sample1",
        text: "How often does your child have difficulty completing homework assignments?",
        type: .scale,
        options: nil,
        category: .academic,
        ageGroups: [.elementary, .middle, .high],
        concerns: [.learning, .attention],
        isRequired: true,
        order: 1
    )

    QuestionView(
        question: sampleQuestion,
        answer: .constant("3"),
        onAnswerSelected: { _ in }
    )
}