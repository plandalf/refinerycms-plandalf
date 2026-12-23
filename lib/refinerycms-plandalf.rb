require 'refinerycms-pages'
require 'digest'
require 'base64'

module Refinery
  module Plandalf
    include ActiveSupport::Configurable
    config_accessor :host, :mode, :every
    self.host = 'admin.plandalf.dev'
    self.mode = 'live'
    self.every = false

    def self.root
      Engine.root
    end

    class Setting < ActiveRecord::Base
      self.table_name = 'refinery_plandalf_settings'
      def self.current
        find_by(id: 1) || new(id: 1, host: Plandalf.host, mode: Plandalf.mode, every: Plandalf.every)
      end

      validate do
        Plandalf.validate(host, mode, every)
      rescue ArgumentError
        errors.add(:base, 'Use a shop hostname ending in .plandalf.dev and choose Live or Test.')
      end
    end

    class State < ActiveSupport::CurrentAttributes
      attribute :shop, :used
    end

    module Part
      private

      def sanitize_content(input)
        safe = super
        return safe unless State.shop && input.equal?(fallback_html) && safe.include?('[plandalf_')

        fragment = Nokogiri::HTML5.fragment(safe)
        fragment.css('p').each do |p|
          next unless p.children.one? && p.children.first.text?
          html = Plandalf.expand(p.text, State.shop.mode)
          next if html.nil?
          State.used = true unless html.empty?
          html.empty? ? p.remove : p.replace(html)
        end
        fragment.to_html.html_safe
      end
    end

    module Delivery
      GUARD = File.read(File.join(__dir__, 'guard.js')).freeze
      HASH = "'sha256-#{Base64.strict_encode64(Digest::SHA256.digest(GUARD))}'"
      def prepare_plandalf
        shop = Setting.current
        State.shop = shop if shop.valid?
      end

      def deliver_plandalf
        shop = State.shop
        return unless shop && (State.used || shop.every) && response.media_type == 'text/html' && response.status == 200

        origin = "https://#{shop.host}"
        if (policy = request.content_security_policy&.dup)
          Plandalf.allow_sources(policy.directives, origin)
          request.content_security_policy = policy
        end
        scripts = "<script>#{GUARD}</script><script async src=\"#{origin}/js/plandalf-sdk.js\"></script>"
        response.body = response.body.sub('</body>') { scripts + '</body>' }
      end
    end

    def self.allow_sources(d, origin)
      paypal = 'https://*.paypal.com'
      objects = 'https://*.paypalobjects.com'
      stripe = %w[https://js.stripe.com https://*.js.stripe.com]
      fonts = 'https://fonts.googleapis.com'
      files = 'https://fonts.gstatic.com'
      {
        'script-src-elem' => [origin, Delivery::HASH, *stripe, paypal, objects],
        'frame-src' => [origin, *stripe, 'https://hooks.stripe.com', paypal],
        'connect-src' => [origin, 'https://countdown.plandalf.dev', 'https://api.stripe.com', paypal, fonts, files],
        'style-src-elem' => ["'unsafe-inline'", fonts],
        'style-src-attr' => ["'unsafe-inline'"],
        'font-src' => ['data:', files],
        'img-src' => ['data:', origin, 'https://plandalf.dev', 'https://*.r2.cloudflarestorage.com', objects]
      }.each do |name, sources|
        existing = d[name] || d[name.sub(/-(elem|attr)$/, '')] || (name == 'frame-src' && d['child-src']) || d['default-src']
        d[name] = (existing - ["'none'"]) | sources if existing
      end
    end

    class Engine < Rails::Engine
      extend Refinery::Engine
      isolate_namespace Refinery::Plandalf
      engine_name :refinery_plandalf

      before_inclusion do
        Refinery::Plugin.register do |plugin|
          plugin.name = 'plandalf'
          plugin.url = proc { Refinery::Core::Engine.routes.url_helpers.plandalf_admin_settings_path }
          plugin.pathname = root
        end
      end

      config.to_prepare do
        Refinery::Pages::PagePartSectionPresenter.prepend Part
        Refinery::PagesController.include Delivery
        Refinery::PagesController.before_action :prepare_plandalf
        Refinery::PagesController.after_action :deliver_plandalf
      end

      config.after_initialize { Refinery.register_extension(Refinery::Plandalf) }
    end
  end
end

require_relative 'refinery/plandalf/markup'
