require "aws-sdk-s3"

SitemapGenerator::Sitemap.
  default_host = "https://wordstothesong.com"
SitemapGenerator::Sitemap.compress = false
SitemapGenerator::Sitemap.sitemaps_host =
  "https://unrared-storage.fly.storage.tigris.dev"
SitemapGenerator::Sitemap.public_path = "public/"
SitemapGenerator::Sitemap.sitemaps_path = "sitemaps/"
SitemapGenerator::Sitemap.public_path = "tmp/"
SitemapGenerator::Sitemap.adapter = SitemapGenerator::AwsSdkAdapter.new("unrared-storage",
  acl: "public-read", # Optional. This is the default.
  cache_control: "private, max-age=0, no-cache", # Optional. This is the default.
  access_key_id: Rails.application.credentials.dig(:aws, :access_key_id),
  secret_access_key: Rails.application.credentials.dig(:aws, :secret_access_key),
  endpoint: "https://fly.storage.tigris.dev",
  region: "auto"
)

SitemapGenerator::Sitemap.create do
  # Put links creation logic here.
  #
  # The root path "/" and sitemap index file are added automatically for you.
  # Links are added to the Sitemap in the order they are specified.
  #
  # Usage: add(path, options={})
  #        (default options are used if you don"t specify)
  #
  # Defaults: :priority => 0.5, :changefreq => "weekly",
  #           :lastmod => Time.now, :host => default_host
  #
  # Examples:
  #
  # Add "/articles"
  #
  #   add articles_path, :priority => 0.7, :changefreq => "daily"

  add songs_path, priority: 0.8, changefreq: "monthly"

  Song.find_each do |song|
    add song_path(song),
      lastmod: song.updated_at,
      changefreq: "weekly"
  end
end
