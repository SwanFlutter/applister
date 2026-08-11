#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint applister.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'applister'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter plugin that provides detailed information about installed applications on Android and iOS devices.'
  s.description      = <<-DESC
A Flutter plugin that provides detailed information about installed applications on Android and iOS devices.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'applister/Sources/applister/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # s.swift_version = '5.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  s.resource_bundles = {'applister_privacy' => ['applister/Sources/applister/PrivacyInfo.xcprivacy']}
end
