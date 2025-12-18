import SwiftUI

struct ProjectsView: View {
    let firstName: String
    let onCreateProject: () -> Void

    var body: some View {
        ZStack {
            // Gradient Background
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.05),
                    Color.purple.opacity(0.05),
                    Color.pink.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                Spacer()

                // Welcome Section
                VStack(spacing: 12) {
                    VStack(spacing: 8) {
                        Text("Hello, \(firstName)!")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        Text("Ready to create your next game?")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }

                    Text("Start your game development journey with a new project")
                        .font(.body)
                        .foregroundStyle(.secondary.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 4)
                }

                // Main Empty State Card
                VStack(spacing: 32) {
                    // Icon with background
                    ZStack {
                        Circle()
                            .fill(.tint.opacity(0.1))
                            .frame(width: 120, height: 120)

                        Circle()
                            .fill(.tint.opacity(0.05))
                            .frame(width: 100, height: 100)

                        Image(systemName: "gamecontroller.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .foregroundStyle(.tint)
                    }
                    .padding(.bottom, 8)

                    VStack(spacing: 16) {
                        VStack(spacing: 8) {
                            Text("No projects yet")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)

                            Text("Every great game starts with an idea.\nLet's turn yours into reality.")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .padding(.horizontal, 24)
                        }

                        // Feature highlights
                        HStack(spacing: 24) {
                            FeatureHighlight(icon: "wrench.and.screwdriver.fill", title: "Multiple Engines")
                            FeatureHighlight(icon: "code", title: "Code Support")
                            FeatureHighlight(icon: "arrow.triangle.2.circlepath", title: "Version Control")
                        }
                        .padding(.horizontal, 16)
                    }

                    // CTA Button
                    VStack(spacing: 16) {
                        Button(action: onCreateProject) {
                            HStack(spacing: 12) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text("Create Your First Project")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 32)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(.capsule)
                            .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)

                        Text("It's free and takes less than a minute")
                            .font(.caption)
                            .foregroundStyle(.secondary.opacity(0.7))
                    }
                }
                .padding(40)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                )
                .padding(.horizontal, 24)
                .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 8)

                Spacer()
            }
            .padding(.vertical, 20)
        }
    }
}

struct FeatureHighlight: View {
    let icon: String
    let title: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 32, height: 32)

            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    ProjectsView(firstName: "Alex", onCreateProject: {})
}