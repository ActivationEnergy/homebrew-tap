cask "glimpse" do
  arch arm: "arm64", intel: "x86_64"

  version "1.3.1"
  sha256 arm:   "09f0e49ba06ab05a149c918d63159cc550e7ad683779290efc864f5452553dc0",
         intel: "3f110b98de6e28c85d5369863d204a06489c33e7880d348bfd22555e31b610da"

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
