require 'refinerycms-plandalf'

def check(result)
  raise caller.first unless result
end

pd = Refinery::Plandalf
%w[plandalf.dev shop.plandalf.dev.evil a..plandalf.dev -x.plandalf.dev].each do |host|
  check(!pd::Setting.new(host: host).valid?)
end
check(pd::Setting.new.valid?)
button = pd.expand(%q{[plandalf_buy_button link='https://shop.example/c/abc?x' label='<script>' frame='bottom' timer='spring' css='" onmouseover="x']}, 'test')
check(button.include?('present="abc"') && button.include?('&lt;script&gt;') && !button.include?(' onmouseover="'))
check(pd.expand("[plandalf_checkout link='a' mode='live']", 'test').include?('mode="live"'))
check(pd.expand("[plandalf_deadline_timer timer='a' frame='bar']", 'test').exclude?('margin'))
["link='bad slug'", "link='https://a/'", "link='a' timer='<>'", "frame='x'", ''].each do |bad|
  check(pd.expand("[plandalf_buy_button #{bad}]", 'live') == '')
end
pd::State.shop = pd::Setting.new
part = Refinery::PagePart.new(title: 'Body', slug: 'body', body: "<p>[plandalf_checkout link='a']</p>")
section = Refinery::Pages::PagePartSectionPresenter.new(part)
check(section.wrapped_html.include?('data-plandalf-mount'))
section.override_html = '<p>Comment [plandalf_checkout link="a"]</p>'.html_safe
check(section.wrapped_html.include?('[plandalf_checkout') && !section.wrapped_html.include?('data-plandalf'))
policy = { 'default-src' => ["'self'"] }
pd.allow_sources(policy, 'https://shop.plandalf.dev')
%w[js.stripe.com *.js.stripe.com hooks.stripe.com api.stripe.com *.paypal.com *.paypalobjects.com fonts.googleapis.com fonts.gstatic.com plandalf.dev *.r2.cloudflarestorage.com countdown.plandalf.dev shop.plandalf.dev].each do |h|
  check(policy.values.flatten.include?("https://#{h}"))
end
check(policy['style-src-elem'].include?("'unsafe-inline'") && policy['img-src'].include?('data:'))
puts 'Passed'
