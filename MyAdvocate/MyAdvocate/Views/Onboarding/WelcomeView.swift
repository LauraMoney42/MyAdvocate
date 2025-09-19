import SwiftUI

struct WelcomeView: View {
    @Binding var currentStep: OnboardingStep

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            // App Icon or Logo
            Image(systemName: "person.fill.checkmark")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            VStack(spacing: 16) {
                Text("Welcome to MyAdvocate")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Your guide to preparing for IEP and 504 plan meetings")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            VStack(spacing: 20) {
                FeatureRow(
                    icon: "lock.shield",
                    title: "Privacy First",
                    description: "All your information stays on your device"
                )

                FeatureRow(
                    icon: "list.clipboard",
                    title: "Personalized Guidance",
                    description: "Tailored questions based on your child's needs"
                )

                FeatureRow(
                    icon: "doc.text",
                    title: "Meeting Preparation",
                    description: "Generate customized documents and questions"
                )
            }
            .padding(.horizontal)

            Spacer()

            Button {
                withAnimation {
                    currentStep = .privacy
                }
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.blue)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

#Preview {
    WelcomeView(currentStep: .constant(.welcome))
}