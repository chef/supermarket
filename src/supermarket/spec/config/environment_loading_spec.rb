require "open3"
require "rbconfig"
require "tmpdir"

RSpec.describe "environment loading" do
  let(:application) { File.expand_path("../../config/application.rb", __dir__) }

  def load_environment(dir)
    script = <<~RUBY
      require ARGV.fetch(0)
      puts ENV.fetch("DOTENV_PRECEDENCE_TEST")
      puts ENV.fetch("DOTENV_FALLBACK_TEST")
    RUBY
    Open3.capture3(
      { "RAILS_ENV" => "production", "DOTENV_PRECEDENCE_TEST" => nil, "DOTENV_FALLBACK_TEST" => nil },
      RbConfig.ruby, "-e", script, application, chdir: dir
    )
  end

  it "prefers environment-specific settings while retaining base defaults" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, ".env"), "DOTENV_PRECEDENCE_TEST=base\nDOTENV_FALLBACK_TEST=base\n")
      File.write(File.join(dir, ".env.production"), "DOTENV_PRECEDENCE_TEST=production\n")

      output, error, status = load_environment(dir)
      expect(status).to be_success, error
      expect(output.lines.map(&:strip).last(2)).to eq(%w{production base})
    end
  end

  it "uses base settings when the environment-specific file is absent" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, ".env"), "DOTENV_PRECEDENCE_TEST=base\nDOTENV_FALLBACK_TEST=base\n")

      output, error, status = load_environment(dir)
      expect(status).to be_success, error
      expect(output.lines.map(&:strip).last(2)).to eq(%w{base base})
    end
  end

  it "loads an environment-specific file without a base file" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, ".env.production"), "DOTENV_PRECEDENCE_TEST=production\nDOTENV_FALLBACK_TEST=production\n")

      output, error, status = load_environment(dir)
      expect(status).to be_success, error
      expect(output.lines.map(&:strip).last(2)).to eq(%w{production production})
    end
  end
end
