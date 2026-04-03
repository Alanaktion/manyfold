module Integrations::Sketchfab
  class BaseDeserializer < Integrations::BaseDeserializer
    USERNAME_PATTERN = /[[:alnum:]\-_.]+/

    RESERVED_PATHS = %w[
      3d-models collections search tags store events blogs developers
      download me i18n signup login logout oauth2 api feed following
    ].freeze

    private

    def api_configured?
      SiteSettings.sketchfab_api_key.present?
    end

    def fetch(api_path)
      connection = Faraday.new do |builder|
        builder.response :json
        builder.response :raise_error
      end
      connection.get("https://api.sketchfab.com/v3/#{api_path}", {},
        {
          Authorization: "Token #{SiteSettings.sketchfab_api_key}",
          Accept: "application/json"
        })
    end

    def canonicalize(uri)
      u = URI.parse(uri)
      return if u.host != "sketchfab.com"
      return unless valid_path?(u.path)
      # Force https
      u.scheme = "https"
      # Remove query and fragment
      u.query = u.fragment = nil
      u.to_s
    rescue URI::InvalidURIError
    end

    def creator_attributes(data)
      return {} if data.nil? || data["username"].nil?
      attempt_creator_match(Integrations::Sketchfab::CreatorDeserializer.parse(data))
    end
  end
end
