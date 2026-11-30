Pod::Spec.new do |spec|
  spec.name         = "Maestra"
  spec.version      = "3.0.0"
  spec.summary      = "SDK for integration with Maestra"
  spec.description  = "This library allows you to integrate data transfer to Maestra"
  spec.homepage     = "https://github.com/maestra-io/ios-sdk"
  spec.author       = { "Maestra" => "support@maestra.io" }
  spec.license      = { :type => "Proprietary", :file => "LICENSE" }
  spec.platform     = :ios, "15.0"
  spec.source       = { :git => "https://github.com/maestra-io/ios-sdk.git", :tag => spec.version }
  spec.source_files  = "Maestra/**/*.{swift}", "SDKVersionProvider/**/*.{swift}"
  spec.exclude_files = "Classes/Exclude"
  spec.resource_bundles = { 
    'Maestra' => ['Maestra/**/*.xcassets', 'Maestra/**/*.xcdatamodeld', 'Maestra/**/*.xcprivacy']
  } 
  spec.swift_version = "5"
  spec.dependency 'MaestraLogger', '3.0.0'

end
