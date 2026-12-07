platform :ios, '16.0'
use_frameworks! :linkage => :static

abstract_target "App" do
  
  #Code style
  pod 'SwiftLint', '~> 0.57.0'
  #CodeGen for resources
  pod 'SwiftGen', '~> 6.6'
  
  target "OpenEdX" do
    inherit! :complete
    workspace './OpenEdX.xcodeproj'
  end
  
  target "Core" do
    project './Core/Core.xcodeproj'
    workspace './Core/Core.xcodeproj'

    target 'CoreTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Authorization" do
    project './Authorization/Authorization.xcodeproj'
    workspace './Authorization/Authorization.xcodeproj'
    
    target 'AuthorizationTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Discovery" do
    project './Discovery/Discovery.xcodeproj'
    workspace './Discovery/Discovery.xcodeproj'
    
    target 'DiscoveryUnitTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "WhatsNew" do
    project './WhatsNew/WhatsNew.xcodeproj'
    workspace './WhatsNew/WhatsNew.xcodeproj'
    
    target 'WhatsNewTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Dashboard" do
    project './Dashboard/Dashboard.xcodeproj'
    workspace './Dashboard/Dashboard.xcodeproj'
    
    target 'DashboardTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Downloads" do
    project './Downloads/Downloads.xcodeproj'
    workspace './Downloads/Downloads.xcodeproj'
    
    target 'DownloadsTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Profile" do
    project './Profile/Profile.xcodeproj'
    workspace './Profile/Profile.xcodeproj'
    
    target 'ProfileTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Course" do
    project './Course/Course.xcodeproj'
    workspace './Course/Course.xcodeproj'
    
    target 'CourseTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Discussion" do
    project './Discussion/Discussion.xcodeproj'
    workspace './Discussion/Discussion.xcodeproj'
    
    target 'DiscussionTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
  target "Theme" do
    project './Theme/Theme.xcodeproj'
    workspace './Theme/Theme.xcodeproj'
    
    target 'ThemeTests' do
      pod 'SwiftyMocky', :git => 'https://github.com/MakeAWishFoundation/SwiftyMocky.git', :tag => '4.2.0'
    end
  end
  
end

# Xcode 26+ rejects the old deployment targets (8.0/11.0) that the SwiftGen and
# SwiftLint pods declare, so align every pod target with the app's minimum.
post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
    end
  end

  # SwiftyMocky 4.2.0 (no newer release) declares `typealias Value` on Optional,
  # which clashes with SwiftUI's Optional: Gesture in newer Xcode SDKs, so no unit
  # test target compiles. Drop the typealiases; the init spells the types out instead.
  mocky_literals = File.join(installer.sandbox.root, 'SwiftyMocky/Sources/SwiftyMocky/Parameter+Literals.swift')
  if File.exist?(mocky_literals)
    source = File.read(mocky_literals)
    patched = source.sub(
      "extension Optional: ExpressibleByDictionaryLiteral where Wrapped: ExpressibleByDictionaryLiteral, Wrapped.Key: Hashable {\n" \
      "    public typealias Key = Wrapped.Key\n" \
      "    public typealias Value = Wrapped.Value\n" \
      "\n" \
      "    public init(dictionaryLiteral elements: (Key, Value)...) {",
      "extension Optional: ExpressibleByDictionaryLiteral where Wrapped: ExpressibleByDictionaryLiteral, Wrapped.Key: Hashable {\n" \
      "    public init(dictionaryLiteral elements: (Wrapped.Key, Wrapped.Value)...) {"
    )
    if patched != source
      File.chmod(0644, mocky_literals)
      File.write(mocky_literals, patched)
    end
  end
end
