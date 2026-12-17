# typed: strict
# frozen_string_literal: true

require "json"
require "shellwords"

class Vitab < Formula
  desc "Vim-native interactive & headless TSV/CSV/GFF/VCF table explorer"
  homepage "https://github.com/ActivationEnergy/ViTab"
  version "0.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/8159185536b7f2c7a8824035abfc99c49b611e95/vitab/v#{version}/vitab-v#{version}-macos-arm64.tar.gz"
      sha256 "b74f1bfbd41b203dbeca8152b68e5acca3e7dce000bf0d8119cbd0b333779a67"
    end

    on_intel do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/8159185536b7f2c7a8824035abfc99c49b611e95/vitab/v#{version}/vitab-v#{version}-macos-x86_64.tar.gz"
      sha256 "538057c2ffafbd6c44b5ccd31aa6c90fa98b876b96d56ae6924e9e1a0f701875"
    end
  end

  on_linux do
    on_arm do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/8159185536b7f2c7a8824035abfc99c49b611e95/vitab/v#{version}/vitab-v#{version}-linux-arm64", using: :nounzip
      sha256 "52a9de20246c1ae119bda626ee27734eb4382ad000a01b5680a3c410d6f5ce80"
      depends_on arch: :arm64
    end

    on_intel do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/8159185536b7f2c7a8824035abfc99c49b611e95/vitab/v#{version}/vitab-v#{version}-linux-x86_64", using: :nounzip
      sha256 "7f364fac0aff2ea7c96bcf304cd69a527152c40aa7e77a4d958fea4bb2d0160b"
      depends_on arch: :x86_64
    end
  end

  def install
    if OS.linux?
      bin.install File.basename(resource.url) => "vitab"
      (bin/"vitab").chmod 0755
    else
      bin.install "vitab"
      doc.install "README.md", "README.zh-CN.md"
    end
    bin.install_symlink "vitab" => "vitdiff"
    bin.install_symlink "vitab" => "vitabdiff"
    generate_completions_from_executable(bin/"vitab", "--completions")
  end

  test do
    %w[vitab vitdiff vitabdiff].each do |name|
      output = shell_output("#{bin}/#{name} --version")
      assert_equal 1, output.lines.length
      assert_match "#{name} #{version} ", output
    end
    assert_match "USAGE:", shell_output("#{bin}/vitab --help")
    assert_equal "vitab", (bin/"vitdiff").readlink.to_s
    assert_equal "vitab", (bin/"vitabdiff").readlink.to_s

    (testpath/"sample.tsv").write <<~TSV
      gene\tscore\tattributes
      TP53\t0.95\tID=g1;Name=TP53;gbkey=mRNA
      BRCA1\t0.40\tID=g2;Name=BRCA1;gbkey=exon
    TSV

    filtered = shell_output("#{bin}/vitab #{testpath}/sample.tsv --filter '$score > 0.5' --cut gene,score --no-tui")
    assert_equal "gene\tscore\nTP53\t0.95\n", filtered

    unpacked = shell_output("#{bin}/vitab #{testpath}/sample.tsv --unpack attributes:Name,gbkey --cut Name,gbkey --no-tui")
    assert_equal "Name\tgbkey\nTP53\tmRNA\nBRCA1\texon\n", unpacked

    before_path = testpath/"sample.tsv"
    after_path = testpath/"changed.tsv"
    after_path.write before_path.read.sub("0.95", "0.96")
    before_arg = Shellwords.escape(before_path.to_s)
    after_arg = Shellwords.escape(after_path.to_s)
    missing_arg = Shellwords.escape((testpath/"missing.tsv").to_s)

    assert_equal "", shell_output("#{bin}/vitdiff --no-tui #{before_arg} #{before_arg}")
    args = "--no-tui --key gene #{before_arg} #{after_arg}"
    changed = shell_output("#{bin}/vitdiff #{args}", 1)
    diff = JSON.parse(changed)
    assert_equal "changed", diff.fetch("kind")
    assert_equal "0.96", diff.fetch("cells").first.fetch("comparison")
    assert_equal changed, shell_output("#{bin}/vitab --diff #{args}", 1)
    assert_equal changed, shell_output("#{bin}/vitabdiff #{args}", 1)
    assert_match "vitdiff:", shell_output("#{bin}/vitdiff --no-tui #{before_arg} #{missing_arg} 2>&1", 2)
  end
end
