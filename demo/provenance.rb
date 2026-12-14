ENV["NO_CONNECTION"] = "1"
require "digest"

RSpec.configure do |config|
  config.before(:suite) do
    examples = RSpec.world.filtered_examples.values.flatten
    expected = "allows a response with multiple values for the same header to be recorded and played back exactly as-is"
    abort "Unexpected example selection" unless examples.map(&:description) == [expected]
    puts "Selected: #{examples.first.full_description}"
    puts "#{RUBY_DESCRIPTION}, Bundler #{Bundler::VERSION}, NO_CONNECTION=#{ENV.fetch('NO_CONNECTION')}"
  end

  config.after(:suite) do
    %w[webmock async-http protocol-http protocol-http1].each do |name|
      spec = Gem.loaded_specs.fetch(name)
      puts "#{spec.full_name} at #{spec.full_gem_path}"
    end
    root = Gem.loaded_specs.fetch("protocol-http1").full_gem_path
    files = $LOADED_FEATURES.grep(%r{/lib/protocol/http1[/.]})
    abort "Unexpected protocol-http1 source" unless files.all? { |f| f.start_with?("#{root}/lib/") }
    path, line = Protocol::HTTP1::Connection.instance_method(:write_response).source_location
    abort "Wrong connection.rb" unless files.include?(path) && path == "#{root}/lib/protocol/http1/connection.rb"
    puts "write_response at #{path}:#{line}, Reason defined: #{Protocol::HTTP1.const_defined?(:Reason, false)}"
    adapter, line = Async::HTTP::WebMockClientWrapper.instance_method(:build_webmock_response).source_location
    puts "build_webmock_response at #{adapter}:#{line}"
    [path, adapter, "spec/acceptance/async_http_client/async_http_client_spec_helper.rb",
      "spec/acceptance/async_http_client/async_http_client_spec.rb",
      "spec/acceptance/shared/complex_cross_concern_behaviors.rb", "Gemfile.lock"].each do |file|
      puts "#{Digest::SHA256.file(file)}  #{file}"
    end
  end
end
