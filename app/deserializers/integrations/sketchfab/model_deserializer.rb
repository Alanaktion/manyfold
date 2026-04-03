class Integrations::Sketchfab::ModelDeserializer < Integrations::Sketchfab::BaseDeserializer
  attr_reader :model_uid

  def deserialize
    return {} unless valid?
    r = fetch "models/#{CGI.escapeURIComponent(@model_uid)}"
    body = r.body
    {
      name: body["name"],
      notes: ReverseMarkdown.convert(body["description"].to_s),
      tag_list: body["tags"]&.pluck("name"),
      file_urls: thumbnail_images(body),
      preview_filename: thumbnail_images(body)&.first&.dig(:filename)
    }.merge(creator_attributes(body["user"]))
  end

  def capabilities
    {
      class: Model,
      name: true,
      notes: true,
      images: true,
      model_files: false,
      creator: true,
      tags: true,
      sensitive: false,
      license: false
    }
  end

  private

  # URL pattern: https://sketchfab.com/3d-models/{slug}-{32-hex-uid}
  def valid_path?(path)
    match = /\A\/3d-models\/[[:alnum:]-]+-([0-9a-f]{32})\Z/.match(path)
    @model_uid = match[1] if match.present?
    match.present?
  end

  def thumbnail_images(body)
    images = body.dig("thumbnails", "images")
    return [] if images.blank?
    images.map { |img| {url: img["url"], filename: filename_from_url(img["url"])} }
  end
end
