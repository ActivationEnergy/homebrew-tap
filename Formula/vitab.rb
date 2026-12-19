# typed: strict
# frozen_string_literal: true

require "json"
require "shellwords"

class Vitab < Formula
  desc "Vim-native interactive & headless TSV/CSV/SAM/GFF/VCF table explorer"
  homepage "https://github.com/ActivationEnergy/ViTab"
  version "0.3.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/82b1ae50d8a9097acd19deccf591a73c24ac364a/vitab/v#{version}/vitab-v#{version}-macos-arm64.tar.gz"
      sha256 "661bacbd203ca23f14872ec0a71099800662301ce91c98f3bc980c99310fe9bc"
    end

    on_intel do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/82b1ae50d8a9097acd19deccf591a73c24ac364a/vitab/v#{version}/vitab-v#{version}-macos-x86_64.tar.gz"
      sha256 "992fb6ce7860bc9e20f76431a97ec7858326f0e5f5f4027f095c2bb30db3f154"
    end
  end

  on_linux do
    on_arm do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/82b1ae50d8a9097acd19deccf591a73c24ac364a/vitab/v#{version}/vitab-v#{version}-linux-arm64", using: :nounzip
      sha256 "365db5543c746dab0a6b1749b58066ea45d63bf9f005694a8fc9f4f9be3d3444"
      depends_on arch: :arm64
    end

    on_intel do
      url "https://raw.githubusercontent.com/ActivationEnergy/homebrew-tap/82b1ae50d8a9097acd19deccf591a73c24ac364a/vitab/v#{version}/vitab-v#{version}-linux-x86_64", using: :nounzip
      sha256 "57a65ebd35eecda4eb215c23060bb5179dcb8591d1502f0659442a7b4b7c8100"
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

    (testpath/"reads.txt").write "r1\t99\tchr1\t101\t60\t4M\t=\t151\t54\tACGT\tIIII\tNM:i:0\n"
    sam_out = shell_output("#{bin}/vitab #{testpath}/reads.txt --filetype sam --cut QNAME,FLAG,MAPQ --no-tui")
    assert_equal "QNAME\tFLAG\tMAPQ\nr1\t99\t60\n", sam_out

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
