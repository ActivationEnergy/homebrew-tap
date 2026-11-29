cask "glimpse" do
  version "1.2.2"
  sha256 "1514599f00bd47791566502753bc508cc49fe871e72d625aeb0cfb84d7207b67"

  url "https://github.com/ActivationEnergy/Glimpse/raw/refs/tags/v#{version}/Releases/v#{version}/Glimpse-#{version}-macOS-universal.dmg"
  name "Glimpse"
  name "一瞥"
  desc "Chinese poetry reader with screen saver or unlock display"
  homepage "https://activationenergy.github.io/Glimpse/"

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
    Full setup guide: https://activationenergy.github.io/Glimpse/#guide
  EOS
end
