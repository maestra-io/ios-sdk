Pod::Spec.new do |spec|
  spec.name         = "MaestraLogger"
  spec.version      = "3.0.0"
  spec.summary      = "SDK for utilities to work with Maestra"
  spec.description  = "Logging and shared utilities used by the Maestra SDK and MaestraNotifications"
  spec.homepage     = "https://github.com/maestra-io/ios-sdk"
  spec.author       = { "Maestra" => "support@maestra.io" }
  spec.license      = { :type => "Proprietary", :file => "LICENSE" }
  spec.platform     = :ios, "15.0"
  spec.source       = { :git => "https://github.com/maestra-io/ios-sdk.git", :tag => "#{spec.version}" }
  spec.source_files  = "MaestraLogger/**/*.{swift}", "SDKVersionProvider/**/*.{swift}"
  spec.exclude_files = "Classes/Exclude"
  spec.resource_bundles = { 
   'MaestraLogger' => ["MaestraLogger/**/*.xcdatamodeld", 'MaestraLogger/**/*.xcprivacy']
  } 
  spec.swift_version = "5"

end
