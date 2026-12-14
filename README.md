# How protocol-http1 affected WebMock’s recording and playback test

[Commitkin](https://www.commitkin.com) runs downstream tests against library pull requests for maintainers. This independent historical demo runs one WebMock example against the [protocol-http1 demo](https://github.com/commitkin/demo-protocol-http1). Neither upstream project sponsors the replay.

The `lib` and `spec` trees and license are from [WebMock ce700d989d01](https://github.com/bblimke/webmock/tree/ce700d989d015ace217f0c2720910abff25a029d). The [existing example](https://github.com/bblimke/webmock/blob/ce700d989d015ace217f0c2720910abff25a029d/spec/acceptance/shared/complex_cross_concern_behaviors.rb#L2-L19) requests two Set-Cookie headers from a local WebMockServer, records the response and compares it to playback. It does not independently assert the text of the status message. The demo excludes the full suite, external requests and the later regression example.

## Replay

WebMock ignores Gemfile.lock. We generated one with Ruby 3.4.8 and Bundler 2.6.9 on x86-64 Linux, narrowing the development dependency on async-http to 0.99.0 in the gemspec and pinning protocol-http1 0.39.0 and protocol-http 0.70.0 in Gemfile. Both source snapshots still report 0.39.0. The shared protocol-http version satisfies both gemspecs. These dependencies reconstruct the comparison and differ from the versions in [the original report](https://github.com/bblimke/webmock/issues/1129).

Commitkin installs a packaged snapshot in a fresh directory and verifies the archive and all other dependencies. The required helper sets NO_CONNECTION=1 before spec_helper loads, checks the example selection, and records actual paths and SHA-256 hashes. Run with each packaged gem selected in the bundle.

```sh
bundle exec rspec -r ./demo/provenance.rb spec/acceptance/async_http_client/async_http_client_spec.rb -e 'multiple values for the same header'
```

For a separate control on the candidate, apply `git apply demo/adapter.patch demo/helper.patch` and run the same command. Both files come from [WebMock a50557eb7f89](https://github.com/bblimke/webmock/commit/a50557eb7f899a9008964d20ce653457527f0fa0). The adapter fix alone lets the request reach the same obsolete lookup in the acceptance helper. The two patches leave the example intact.
