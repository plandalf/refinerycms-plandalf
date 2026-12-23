Gem::Specification.new do |s|
  s.name = 'refinerycms-plandalf'
  s.version = '1.0.0'
  s.authors = ['Plandalf']
  s.email = 'hello@plandalf.com'
  s.license = 'MIT'
  s.homepage = 'https://github.com/plandalf/refinerycms-plandalf'
  s.summary = 'Buy buttons, inline Checkouts and Deadline timers for Refinery page parts'
  s.files = Dir['{app,config,db,lib}/**/*'].select { |f| File.file?(f) } + %w[README.md LICENSE CHANGELOG.md logo.png]
  s.required_ruby_version = '>= 3.4'
  s.add_dependency 'refinerycms-pages', '~> 4.1.1'
end
