# frozen_string_literal: true

require "spec_helper"

# Requiring the gem must leave the host's engine choice alone:
# Lutaml::Model::Config.configure at require time switched every
# lutaml-model consumer in the process onto this gem's lane, and the
# host's serialization followed (metanorma-standoc's UnitsML → MathML
# round-trip lost its MathML namespace declarations under the 1.2.4
# lane, lutaml/ogc-gml#35 — the same defect metanorma#760 fixed for
# metanorma's own require-time configure). The suite's spec_helper
# requires the gem itself, so the contract probes a fresh process.
RSpec.describe "the require-time adapter contract" do
  it "does not switch the host's xml adapter at require time" do
    probe = <<~'RUBY'
      require "lutaml/model"
      Lutaml::Model::Config.configure do |config|
        config.xml_adapter_type = :moxml
      end
      require "ogc/gml"
      puts Lutaml::Model::Config.xml_adapter_type
    RUBY
    result = IO.popen(["bundle", "exec", "ruby", "-e", probe], &:read)
    expect(result.strip).to eq("moxml")
  end
end
