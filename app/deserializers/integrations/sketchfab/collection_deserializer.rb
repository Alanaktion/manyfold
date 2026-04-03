class Integrations::Sketchfab::CollectionDeserializer < Integrations::Sketchfab::BaseDeserializer
  attr_reader :collection_uid

  def deserialize
    return {} unless valid?
    r = fetch "collections/#{CGI.escapeURIComponent(@collection_uid)}"
    models_r = fetch "collections/#{CGI.escapeURIComponent(@collection_uid)}/models"
    model_urls = models_r.body["results"]&.map do |m|
      "https://sketchfab.com/3d-models/#{m["uid"]}"
    end
    {
      name: r.body["name"],
      models: model_urls
    }.merge(creator_attributes(r.body["user"]))
  end

  def capabilities
    {
      class: Collection,
      name: true,
      notes: false,
      creator: true,
      models: true
    }
  end

  private

  # URL pattern: https://sketchfab.com/{username}/collections/{collection-uid}
  def valid_path?(path)
    match = /\A\/(#{USERNAME_PATTERN})\/collections\/([0-9a-f]{32})\Z/o.match(CGI.unescape(path))
    if match.present?
      @username = match[1]
      @collection_uid = match[2]
    end
    match.present?
  end
end
