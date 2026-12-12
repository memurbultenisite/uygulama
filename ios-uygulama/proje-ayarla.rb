# iOS projesine Firebase dosyasını, Apple ile giriş yetkisini ve iOS 15 alt sınırını ekler
require 'xcodeproj'
proj = Xcodeproj::Project.open('ios/App/App.xcodeproj')
app = proj.targets.find { |t| t.name == 'App' }
grup = proj.main_group.find_subpath('App', false) || proj.main_group
unless grup.files.any? { |f| f.path == 'GoogleService-Info.plist' }
  ref = grup.new_reference('GoogleService-Info.plist')
  app.resources_build_phase.add_file_reference(ref)
end
File.write('ios/App/App/App.entitlements', <<~XML)
  <?xml version="1.0" encoding="UTF-8"?>
  <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
  <plist version="1.0"><dict>
    <key>com.apple.developer.applesignin</key><array><string>Default</string></array>
  </dict></plist>
XML
grup.new_reference('App.entitlements') unless grup.files.any? { |f| f.path == 'App.entitlements' }
app.build_configurations.each do |c|
  c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'App/App.entitlements'
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end
proj.save
puts 'Proje ayarlandı'
