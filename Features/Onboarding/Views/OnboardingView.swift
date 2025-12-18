import SwiftUI
import AVKit

struct OnboardingView: View {
    @Environment(\.colorScheme) var colorScheme
    @AppStorage("firstName") var firstName: String = ""
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @State private var tempFirstName: String = ""

    private var videoURL: URL? {
        Bundle.main.url(forResource: "onboarding", withExtension: "mp4")
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Video background or fallback
                if let url = videoURL {
                    let player = AVPlayer(url: url)
                    VideoPlayerView(player: player)
                        .edgesIgnoringSafeArea(.all)
                        .onAppear {
                            player.play()
                            player.isMuted = true // Mute for onboarding
                        }
                        .onDisappear {
                            player.pause()
                        }
                } else {
                    // Fallback: Animated gradient background
                    LinearGradient(gradient: Gradient(colors: [
                        ThemeColors.primary(for: colorScheme),
                        ThemeColors.accent(for: colorScheme),
                        ThemeColors.secondary(for: colorScheme)
                    ]), startPoint: .topLeading, endPoint: .bottomTrailing)
                    .edgesIgnoringSafeArea(.all)
                    .animation(.linear(duration: 5).repeatForever(autoreverses: true), value: colorScheme)
                }

                // Form card overlay
                GeometryReader { geometry in
                    HStack {
                        Spacer()
                        VStack(alignment: .center, spacing: 30) {
                            Spacer()
                            ZStack {
                                // Card background
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(ThemeColors.card(for: colorScheme).opacity(0.9))
                                    .shadow(radius: 10)
                                    .frame(width: 450, height: 500)

                                VStack(alignment: .center, spacing: 30) {
                                    Image(systemName: "gamecontroller.fill")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 80, height: 80)
                                        .foregroundColor(ThemeColors.primary(for: colorScheme))

                                    Text("Welcome to OGDD!")
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(ThemeColors.cardForeground(for: colorScheme))
                                        .multilineTextAlignment(.center)

                                    Text("Let's get started by telling us your first name.")
                                        .font(.system(size: 20, weight: .regular))
                                        .foregroundColor(ThemeColors.mutedForeground(for: colorScheme))
                                        .multilineTextAlignment(.center)
                                        .frame(maxWidth: 350)

                                    TextField("Enter your first name", text: $tempFirstName)
                                        .font(.system(size: 20))
                                        .padding(.vertical, 15)
                                        .padding(.horizontal, 20)
                                        .background(ThemeColors.input(for: colorScheme))
                                        .cornerRadius(10)
                                        .frame(maxWidth: 350)
                                        .autocapitalization(.words)
                                        .disableAutocorrection(true)
                                        .foregroundColor(ThemeColors.cardForeground(for: colorScheme))

                                    Button("Continue") {
                                        firstName = tempFirstName
                                        hasCompletedOnboarding = true
                                    }
                                    .font(.system(size: 20, weight: .semibold))
                                    .padding(.vertical, 15)
                                    .padding(.horizontal, 40)
                                    .background(tempFirstName.isEmpty ? ThemeColors.muted(for: colorScheme) : ThemeColors.primary(for: colorScheme))
                                    .foregroundColor(tempFirstName.isEmpty ? ThemeColors.mutedForeground(for: colorScheme) : ThemeColors.primaryForeground(for: colorScheme))
                                    .cornerRadius(10)
                                    .frame(maxWidth: 350)
                                    .disabled(tempFirstName.isEmpty)
                                }
                                .padding(40)
                            }
                            Spacer()
                        }
                        .frame(width: geometry.size.width / 2) // Right half of screen
                    }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Forces full-screen single column on iPad
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
            .previewDevice(PreviewDevice(rawValue: "iPad Pro (12.9-inch) (6th generation)"))
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
