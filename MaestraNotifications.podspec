Pod::Spec.new do |spec|
  spec.name         = "MaestraNotifications"
  spec.version      = "3.0.0"
  spec.summary      = "SDK for integration notifications with Maestra"
  spec.description  = "This library allows you to integrate notifications and transfer them to Maestra"
  spec.homepage     = "https://github.com/maestra-io/ios-sdk"
  spec.author       = { "Maestra" => "support@maestra.io" }
  spec.license      = { :type => "Proprietary", :file => "LICENSE" }
  spec.platform     = :ios, "15.0"
  spec.source       = { :git => "https://github.com/maestra-io/ios-sdk.git", :tag => spec.version }
  spec.source_files  = "MaestraNotifications/**/*.{swift}", "SDKVersionProvider/**/*.{swift}"
  spec.exclude_files = "Classes/Exclude"
  spec.resource_bundles = { 
    'MaestraNotifications' => ['MaestraNotifications/**/*.xcprivacy'] 
  }
  spec.swift_version = "5"

end
