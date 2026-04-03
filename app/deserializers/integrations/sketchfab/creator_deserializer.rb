class Integrations::Sketchfab::CreatorDeserializer < Integrations::Sketchfab::BaseDeserializer
  attr_reader :username

  def deserialize
    return {} unless valid?
    r = fetch "users/#{CGI.escapeURIComponent(@username)}"
    self.class.parse(r.body)
  end

  def self.parse(data)
    username = data["username"]
    {
      name: data["displayName"].presence || username,
      slug: username&.parameterize,
      notes: ReverseMarkdown.convert(data["biography"].to_s),
      links_attributes: [{url: data["publicProfileUrl"] || "https://sketchfab.com/#{ERB::Util.u(username)}"}],
      avatar_remote_url: data.dig("avatar", "images")&.max_by { |img| img["width"].to_i }&.dig("url")
    }
  end

  def capabilities
    {
      class: Creator,
      name: true,
      slug: true,
      notes: true
    }
  end

  private

  # URL pattern: https://sketchfab.com/{username}
  def valid_path?(path)
    decoded = CGI.unescape(path)
    match = /\A\/(#{USERNAME_PATTERN})\Z/o.match(decoded)
    if match.present?
      return false if RESERVED_PATHS.include?(match[1].downcase)
      @username = match[1]
      true
    else
      false
    end
  end
end
