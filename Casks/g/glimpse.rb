cask "glimpse" do
  arch arm: "arm64", intel: "x86_64"

  version "1.3.0"
  sha256 arm:   "ed48980167e976b7b086923f78a748529103f7b2de23098ca834f47eed7abdb2",
         intel: "28c6bad3bbd192cf6d044b68cf63dc9706795769242a15a9cd4f955189829a63"

  url "https://github.com/ActivationEnergy/Glimpse/raw/refs/tags/v#{version}/Releases/v#{version}/Glimpse-#{version}-macOS-#{arch}.dmg"
  name "Glimpse"
  name "一瞥"
  desc "Chinese poetry and calligraphy reader with screen saver or unlock display"
  homepage "https://activationenergy.github.io/apps/glimpse/"

  depends_on macos: :sonoma

  app "Glimpse.app"

  caveats <<~EOS
    This public test build uses ad-hoc signing and has not been notarized by Apple.
    Choose screen saver or unlock display in Glimpse Settings.
    For unlock display, switch away from Glimpse in macOS Screen Saver settings,
    return to Glimpse and recheck, then keep the app running or enable login launch.
    Homebrew manages the app only. To install or update the separate screen saver,
    use “安装 / 更新屏保” in Glimpse, choose Replace if prompted, then check its
    installed version in Glimpse and preview it in macOS Screen Saver settings.
    If the preview stays blank after updating, log out and back in to reload the screen saver.
    Full setup guide: https://activationenergy.github.io/apps/glimpse/docs/getting-started/#guide
  EOS
end
