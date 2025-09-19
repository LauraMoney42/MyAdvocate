import SwiftUI

struct PrivacyView: View {
    @Binding var currentStep: OnboardingStep

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    // Header - Optimized for no scrolling
                    VStack(spacing: 12) {
                        Text("Privacy Protected")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text("We take your family's privacy seriously")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    // Privacy Commitments
                    VStack(spacing: 16) {
                        PrivacyFeature(
                            icon: "iphone",
                            title: "Everything Stays on Your Device",
                            description: "All information is stored locally on your iPhone. Nothing is sent to our servers or the cloud."
                        )

                        PrivacyFeature(
                            icon: "person.slash",
                            title: "No Accounts Required",
                            description: "No sign-ups, no usernames, no tracking. You remain completely anonymous."
                        )

                        PrivacyFeature(
                            icon: "eye.slash",
                            title: "No Data Collection",
                            description: "We never collect, store, or share any personal information about you or your child."
                        )

                        PrivacyFeature(
                            icon: "square.and.arrow.up",
                            title: "You Control Sharing",
                            description: "Only you decide what to export or share. Nothing leaves your device without your explicit action."
                        )
                    }
                    .padding(.horizontal)

                    // Legal Disclaimer - Critical: Must be fully visible
                    VStack(spacing: 12) {
                        Text("Important Disclaimer")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)

                        Text("MyAdvocate provides educational information only and does not constitute legal advice. For specific legal matters, please consult with a qualified attorney specializing in special education law.")
                            .font(.callout)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 16)
                    }
                    .padding(.all, 20)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                            .padding(.horizontal)
                    )

                    // Action Buttons - Always visible at bottom
                    VStack(spacing: 12) {
                        Button {
                            withAnimation {
                                currentStep = .stateSelection
                            }
                        } label: {
                            Text("I Understand - Continue")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.blue)
                                .cornerRadius(12)
                        }

                        Button {
                            withAnimation {
                                currentStep = .welcome
                            }
                        } label: {
                            Text("Back")
                                .font(.body)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .frame(minHeight: geometry.size.height)
            }
        }
        .navigationBarHidden(true)
    }
}

struct PrivacyFeature: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.green)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
    }
}

#Preview {
    PrivacyView(currentStep: .constant(.privacy))
}