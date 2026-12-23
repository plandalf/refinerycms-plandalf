# frozen_string_literal: true

require 'cgi'
require 'uri'

# Validate at render time, before any untrusted text reaches the layout.
module Refinery::Plandalf
  HOST = /\A(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+plandalf\.dev\z/i
  MODES = %w[live test].freeze
  OPTIONS = {
    'plandalf_buy_button' => {
      'frame' => %w[modal slideout bottom fullscreen], 'mode' => MODES,
      'size' => %w[compact standard wide fullscreen], 'align' => %w[left center right],
      'timer' => nil, 'label' => nil, 'css' => nil
    },
    'plandalf_checkout' => { 'mode' => MODES },
    'plandalf_deadline_timer' => { 'frame' => %w[inline bar banner] }
  }.freeze

  def self.validate(host, mode, every)
    unless host.is_a?(String) && host.ascii_only? && host.size <= 253 && HOST.match?(host) &&
           MODES.include?(mode) && [true, false].include?(every)
      raise ArgumentError, "Plandalf invalid settings"
    end
  end

  def self.render(kind, slug, options, default, file)
    validate("admin.plandalf.dev", default, false)
    rules = OPTIONS.fetch(kind)
    args = options.transform_keys(&:to_s)
    args.each do |key, value|
      unless rules.key?(key) && value.is_a?(String) && !value.strip.empty? &&
             (!rules[key] || rules[key].include?(value))
        raise ArgumentError, "#{file} invalid #{key}"
      end
    end
    raise ArgumentError, "#{file} invalid Checkout link or Timer slug" unless slug.is_a?(String)
    slug = slug.strip
    if kind != "plandalf_deadline_timer" && slug.match?(%r{\Ahttps?://}i)
      url = URI.parse(slug) rescue nil
      unless url&.host && !url.userinfo && HOST.match?("#{url.host}.plandalf.dev")
        raise ArgumentError, "#{file} invalid Checkout link"
      end
      slug = url.path.split("/").last.to_s
    end
    unless /\A[\w-]+\z/.match?(slug) && /\A[\w-]+\z/.match?(args.fetch("timer", "ok"))
      raise ArgumentError, "#{file} invalid Checkout link or Timer slug"
    end
    mode = args.fetch("mode", default)
    case kind
    when "plandalf_checkout"
      %(<div data-plandalf-mount="#{slug}" data-plandalf-mode="#{mode}" style="margin:1em 0; isolation: isolate; width: 100%"></div>)
    when "plandalf_deadline_timer"
      %(<div data-plandalf-promo="#{slug}" data-plandalf-frame="#{args.fetch("frame","inline")}"></div>)
    else
      timer = args["timer"] && %( data-plandalf-apply-promo="#{args["timer"]}")
      %(<div style="margin:1em 0;text-align:#{args.fetch("align","left")}">) +
        %(<button type="button" class="#{CGI.escapeHTML(args.fetch("css","plandalf-button"))}" ) +
        %(style="float:none;width:auto;background:#12645d;color:white;padding:.7em 1.3em;border:0;border-radius:8px;font:inherit;cursor:pointer" ) +
        %(data-plandalf-present="#{slug}" data-plandalf-mode="#{mode}" data-plandalf-frame="#{args.fetch("frame","modal")}" ) +
        %(data-plandalf-size="#{args.fetch("size","standard")}"#{timer}>#{CGI.escapeHTML(args.fetch("label","Buy now"))}</button></div>)
    end
  end

  def self.expand(text, mode)
    match = /\A\[(plandalf_buy_button|plandalf_checkout|plandalf_deadline_timer)([^\]]*)\]\z/.match(text.strip)
    return unless match

    args = {}
    rest = match[2]
    until rest.strip.empty?
      pair = /\A\s+(\w+)=(['"])(.*?)\2/.match(rest)
      return '' unless pair && !args.key?(pair[1])
      args[pair[1]] = pair[3]
      rest = pair.post_match
    end
    slug = args.delete(match[1].end_with?('timer') ? 'timer' : 'link')
    render(match[1], slug, args, mode, 'Page part')
  rescue ArgumentError
    ''
  end
end
