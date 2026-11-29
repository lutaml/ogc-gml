# frozen_string_literal: true

RSpec.describe Ogc::Gml do
  it "has a version number" do
    expect(Ogc::Gml::VERSION).not_to be_nil
  end

  # Requiring the gem must leave the host's engine choice alone:
  # Lutaml::Model::Config.configure at require time switched every
  # lutaml-model consumer in the process onto this gem's lane, and the
  # host's serialization followed (metanorma-standoc's UnitsML → MathML
  # round-trip lost its MathML namespace declarations under the 1.2.4
  # lane, lutaml/ogc-gml#35 — the same defect metanorma#760 fixed for
  # metanorma's own require-time configure). The suite's spec_helper
  # requires the gem itself, so the contract probes a fresh process.
  it "does not switch the host's xml adapter at require time" do
    probe = <<~RUBY
      require "lutaml/model"
      Lutaml::Model::Config.configure do |config|
        config.xml_adapter_type = :moxml
      end
      require "ogc/gml"
      puts Lutaml::Model::Config.xml_adapter_type
    RUBY
    # The parent process already carries the bundle's resolved load
    # path; the child reuses it directly (CI rake environments have no
    # `bundle` binary on PATH, and the check runs on Windows too).
    args = $LOAD_PATH.map { |path| "-I#{path}" }
    result = IO.popen([RbConfig.ruby, *args, "-e", probe], &:read)
    expect(result.strip.lines.last.to_s.strip).to eq("moxml")
  end
end
